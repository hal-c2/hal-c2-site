import QtQuick
import QtQuick.Effects
import Ljos.Core
import Ljos.Blocks
import Site

// Glass shell: "Graphite glass" in the shape of a Mac app. A rounded
// floating window rests on a soft atmospheric backdrop wash with a
// hairline edge and inner specular highlight. Decorative traffic lights
// sit top-left in a translucent source-list sidebar (`site.nav.large`),
// while an opaque content column holds a unified toolbar and the page.
// Narrow, a phone's, the window runs edge to edge and the sidebar slides
// in as a sheet.
Rectangle {
    id: shell
    objectName: "glassShell"

    property var site: null
    readonly property var router: site ? site.router : null
    readonly property bool wide: site ? site.preferences.wide : width >= 1000
    readonly property bool calm: site ? site.preferences.calm : false
    readonly property bool menuOpen: site ? site.menuOpen && !wide : false
    readonly property string route: router ? router.route : "/"
    readonly property string routeTitle: router ? router.nameOf(route) : ""
    readonly property int pageWidest: 1040

    property bool sidebarOpen: true
    property bool restored: false
    readonly property int frameInset: wide ? 14 : 0
    readonly property int windowRadius: wide ? 16 : 0
    readonly property int rim: wide ? 1 : 0
    readonly property int toolbarHeight: 52
    readonly property int sidebarWidth: wide && sidebarOpen ? 236 : 0

    function restoreState() {
        if (!site || restored)
            return;
        var saved = site.kept(objectName);
        if (saved && typeof saved.sidebarOpen === "boolean")
            sidebarOpen = saved.sidebarOpen;
        restored = true;
    }

    onSiteChanged: restoreState()
    Component.onCompleted: restoreState()
    onSidebarOpenChanged: {
        if (site && restored)
            site.keep(objectName, { sidebarOpen: sidebarOpen });
    }
    onMenuOpenChanged: {
        if (menuOpen)
            shell.forceActiveFocus();
    }
    Keys.onEscapePressed: {
        if (shell.menuOpen && shell.site)
            shell.site.menuOpen = false;
    }

    // Colours and type drawn solely from site.theme.
    QtObject {
        id: look
        readonly property bool dark: shell.site ? shell.site.theme.dark : true
        readonly property color canvas: shell.site ? shell.site.theme.canvas : "transparent"
        readonly property color surface: shell.site ? shell.site.theme.surface : "transparent"
        readonly property color surfaceRaised: shell.site ? shell.site.theme.surfaceRaised : "transparent"
        readonly property color surfaceHover: shell.site ? shell.site.theme.surfaceHover : "transparent"
        readonly property color surfacePressed: shell.site ? shell.site.theme.surfacePressed : "transparent"
        readonly property color surfaceSelected: shell.site ? shell.site.theme.surfaceSelected : "transparent"
        readonly property color border: shell.site ? shell.site.theme.border : "transparent"
        readonly property color divider: shell.site ? shell.site.theme.divider : "transparent"
        readonly property color focusRing: shell.site ? shell.site.theme.focusRing : "transparent"
        readonly property color accent: shell.site ? shell.site.theme.accent : "transparent"
        readonly property color text: shell.site ? shell.site.theme.text : "transparent"
        readonly property color textMuted: shell.site ? shell.site.theme.textMuted : "transparent"
        readonly property color danger: shell.site ? shell.site.theme.danger : "transparent"
        readonly property color accent2: shell.site ? shell.site.theme.accent2 : "transparent"
        readonly property color accent3: shell.site ? shell.site.theme.accent3 : "transparent"
        readonly property color glow: shell.site ? shell.site.theme.glow : "transparent"
        readonly property color washStart: shell.site ? shell.site.theme.washStart : "transparent"
        readonly property color washEnd: shell.site ? shell.site.theme.washEnd : "transparent"
        readonly property color stage: shell.site ? shell.site.theme.stage : "transparent"
        readonly property color stageEdge: shell.site ? shell.site.theme.stageEdge : "transparent"
        readonly property color stageShadow: shell.site ? shell.site.theme.stageShadow : "transparent"
        readonly property color onCanvasStrong: shell.site ? shell.site.theme.onCanvasStrong : "transparent"
        readonly property color scrim: shell.site ? shell.site.theme.scrim : "transparent"
        readonly property string sans: shell.site ? shell.site.theme.sans : "sans-serif"
        readonly property string mono: shell.site ? shell.site.theme.mono : "monospace"
    }

    // Reusable decorative macOS traffic lights tinted strictly from site.theme.
    component TrafficLights: Row {
        id: lights
        readonly property color rim: Qt.alpha(look.onCanvasStrong, look.dark ? 0.14 : 0.12)
        spacing: 8
        Accessible.ignored: true

        Rectangle {
            width: 12
            height: 12
            radius: 6
            color: Qt.alpha(look.danger, look.dark ? 0.92 : 0.85)
            border.width: 1
            border.color: lights.rim
        }
        Rectangle {
            width: 12
            height: 12
            radius: 6
            color: Qt.alpha(look.accent3, look.dark ? 0.85 : 0.78)
            border.width: 1
            border.color: lights.rim
        }
        Rectangle {
            width: 12
            height: 12
            radius: 6
            color: Qt.alpha(look.accent2, look.dark ? 0.90 : 0.82)
            border.width: 1
            border.color: lights.rim
        }
    }

    // Subtle macOS toolbar icon button (sidebar toggle / sheet close).
    component GlassButton: Rectangle {
        id: btn
        property string iconName: ""
        property string label: ""
        signal pressed

        width: 32
        height: 32
        radius: 8
        color: area.pressed ? look.surfacePressed : area.containsMouse ? look.surfaceHover : "transparent"
        border.width: activeFocus ? 2 : 0
        border.color: look.focusRing
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: label
        Accessible.onPressAction: () => btn.pressed()
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                btn.pressed();
                event.accepted = true;
            }
        }

        Glyph {
            anchors.centerIn: parent
            name: btn.iconName
            size: 16
            color: area.containsMouse ? look.text : look.textMuted
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            Accessible.ignored: true
            onClicked: btn.pressed()
        }
    }

    width: parent ? parent.width : 1440
    height: parent ? parent.height : 900
    color: shell.wide ? look.stage : look.canvas
    clip: true

    // Soft desktop wallpaper wash behind the floating window (desktop only).
    Item {
        id: backdropWash
        anchors.fill: parent
        visible: shell.wide
        Accessible.ignored: true

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: look.stage }
                GradientStop { position: 1.0; color: look.dark ? Qt.darker(look.stage, 1.12) : Qt.darker(look.stage, 1.04) }
            }
        }

        // Atmospheric colour clouds behind the translucent sidebar and top edge.
        Item {
            id: washOrbs
            anchors.fill: parent
            visible: false

            Rectangle {
                x: -120
                y: -140
                width: Math.round(parent.width * 0.56)
                height: Math.round(parent.height * 0.65)
                radius: width / 2
                color: look.washStart
            }
            Rectangle {
                x: Math.round(parent.width * 0.42)
                y: Math.round(parent.height * 0.34)
                width: Math.round(parent.width * 0.54)
                height: Math.round(parent.height * 0.62)
                radius: width / 2
                color: look.washEnd
            }
            Rectangle {
                x: -40
                y: Math.round(parent.height * 0.52)
                width: 420
                height: 420
                radius: 210
                color: Qt.alpha(look.accent2, look.dark ? 0.14 : 0.10)
            }
        }

        MultiEffect {
            anchors.fill: washOrbs
            source: washOrbs
            blurEnabled: true
            blur: 0.9
            blurMax: 64
        }
    }

    // Soft ambient shadow cast by the floating Mac window on desktop.
    RectangularShadow {
        visible: shell.wide
        x: windowFrame.x
        y: windowFrame.y
        width: windowFrame.width
        height: windowFrame.height
        radius: shell.windowRadius
        blur: 36
        spread: 0
        offset.y: 12
        color: look.stageShadow
        Accessible.ignored: true
    }

    // The Mac app window itself: hairline outer edge, translucent sidebar + opaque content column.
    Rectangle {
        id: windowFrame
        x: shell.frameInset
        y: shell.frameInset
        width: Math.max(0, parent.width - 2 * shell.frameInset)
        height: Math.max(0, parent.height - 2 * shell.frameInset)
        radius: shell.windowRadius
        color: "transparent"
        border.width: shell.rim
        border.color: look.stageEdge
        clip: true

        // Desktop translucent source-list sidebar.
        Rectangle {
            id: sidebar
            objectName: "glassSidebar"
            visible: shell.wide && width > 0
            x: shell.rim
            y: shell.rim
            width: shell.sidebarWidth
            height: Math.max(0, parent.height - 2 * shell.rim)
            topLeftRadius: Math.max(0, shell.windowRadius - shell.rim)
            bottomLeftRadius: Math.max(0, shell.windowRadius - shell.rim)
            color: Qt.alpha(look.surface, look.dark ? 0.78 : 0.74)
            clip: true
            Accessible.role: Accessible.Section
            Accessible.name: t`Navigation`

            Behavior on width {
                NumberAnimation {
                    duration: shell.calm ? 0 : 220
                    easing.type: Easing.OutCubic
                }
            }

            // Subtle vertical glass sheen inside the sidebar.
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Vertical
                    GradientStop { position: 0.0; color: Qt.alpha(look.onCanvasStrong, look.dark ? 0.06 : 0.34) }
                    GradientStop { position: 0.35; color: "transparent" }
                    GradientStop { position: 1.0; color: Qt.alpha(look.stage, look.dark ? 0.16 : 0.08) }
                }
                Accessible.ignored: true
            }

            // Sidebar top row: decorative traffic lights + collapse button.
            Item {
                id: sidebarTop
                width: 236
                height: shell.toolbarHeight

                TrafficLights {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                }

                GlassButton {
                    x: parent.width - width - 10
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "sidebar"
                    label: t`Hide sidebar`
                    onPressed: shell.sidebarOpen = false
                }
            }

            // Brand + source list navigation inside a scrollable area.
            Flickable {
                x: 0
                y: sidebarTop.height
                width: 236
                height: Math.max(0, parent.height - sidebarTop.height - sidebarFooter.height)
                contentWidth: width
                contentHeight: sidebarCol.implicitHeight + 24
                clip: true

                Column {
                    id: sidebarCol
                    x: 16
                    y: 4
                    width: parent.width - 32
                    spacing: 14

                    Row {
                        Slot { name: "site.brand.small" }
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: Qt.alpha(look.divider, 0.8)
                    }

                    Text {
                        text: t`SECTIONS`
                        color: look.textMuted
                        font.family: look.sans
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        font.letterSpacing: 0.9
                    }

                    Column {
                        width: parent.width
                        Slot { name: "site.nav.large" }
                    }
                }
            }

            // Quiet footer showing active route path.
            Item {
                id: sidebarFooter
                y: parent.height - height
                width: 236
                height: 40

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Qt.alpha(look.divider, 0.8)
                }

                Text {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 32
                    elide: Text.ElideRight
                    text: shell.route
                    color: look.textMuted
                    font.family: look.mono
                    font.pixelSize: 11
                }
            }

            // Right hairline separating translucent sidebar from opaque content.
            Rectangle {
                x: parent.width - 1
                width: 1
                height: parent.height
                color: look.divider
            }
        }

        // Opaque content column: unified toolbar + page area.
        Rectangle {
            id: contentPane
            x: shell.wide ? shell.rim + sidebar.width : 0
            y: shell.rim
            width: Math.max(0, parent.width - x - shell.rim)
            height: Math.max(0, parent.height - 2 * shell.rim)
            topLeftRadius: shell.wide && !shell.sidebarOpen ? Math.max(0, shell.windowRadius - shell.rim) : 0
            bottomLeftRadius: shell.wide && !shell.sidebarOpen ? Math.max(0, shell.windowRadius - shell.rim) : 0
            topRightRadius: Math.max(0, shell.windowRadius - shell.rim)
            bottomRightRadius: Math.max(0, shell.windowRadius - shell.rim)
            color: look.canvas

            // Unified toolbar.
            Rectangle {
                id: toolbar
                z: 3
                width: parent.width
                height: shell.toolbarHeight
                topLeftRadius: parent.topLeftRadius
                topRightRadius: parent.topRightRadius
                color: look.canvas
                Accessible.role: Accessible.Section
                Accessible.name: "HAL-C2"

                Rectangle {
                    y: parent.height - 1
                    width: parent.width
                    height: 1
                    color: look.divider
                }

                // Left side of toolbar.
                Row {
                    id: toolbarLeft
                    x: shell.wide ? 16 : 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    // Phone: menu trigger + compact brand.
                    Row {
                        visible: !shell.wide
                        anchors.verticalCenter: parent.verticalCenter
                        Slot { name: "site.menu" }
                    }
                    Row {
                        visible: !shell.wide
                        anchors.verticalCenter: parent.verticalCenter
                        Slot { name: "site.brand.small" }
                    }

                    // Desktop (sidebar collapsed): traffic lights, expand button, brand.
                    TrafficLights {
                        visible: shell.wide && !shell.sidebarOpen
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    GlassButton {
                        visible: shell.wide && !shell.sidebarOpen
                        anchors.verticalCenter: parent.verticalCenter
                        iconName: "sidebar"
                        label: t`Show sidebar`
                        onPressed: shell.sidebarOpen = true
                    }
                    Row {
                        visible: shell.wide && !shell.sidebarOpen
                        anchors.verticalCenter: parent.verticalCenter
                        Slot { name: "site.brand.small" }
                    }

                    // Desktop (sidebar open): window title + quiet route chip.
                    Text {
                        visible: shell.wide && shell.sidebarOpen
                        anchors.verticalCenter: parent.verticalCenter
                        text: shell.routeTitle
                        color: look.text
                        font.family: look.sans
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                    }
                    Rectangle {
                        visible: shell.wide && shell.sidebarOpen
                        anchors.verticalCenter: parent.verticalCenter
                        width: routePillText.implicitWidth + 14
                        height: 22
                        radius: 6
                        color: look.surface
                        border.width: 1
                        border.color: look.divider

                        Text {
                            id: routePillText
                            anchors.centerIn: parent
                            text: shell.route
                            color: look.textMuted
                            font.family: look.mono
                            font.pixelSize: 11
                        }
                    }
                }

                // Right side of toolbar: switcher, preferences, GitHub, CTA (desktop) or compact switcher (phone).
                Row {
                    id: toolbarRight
                    x: parent.width - width - (shell.wide ? 14 : 10)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Row {
                        visible: shell.wide
                        anchors.verticalCenter: parent.verticalCenter
                        Slot { name: "site.switcher" }
                    }
                    Row {
                        visible: shell.wide
                        anchors.verticalCenter: parent.verticalCenter
                        Slot { name: "site.preferences" }
                    }
                    Row {
                        visible: shell.wide
                        anchors.verticalCenter: parent.verticalCenter
                        Slot { name: "site.github" }
                    }
                    Row {
                        visible: shell.wide
                        anchors.verticalCenter: parent.verticalCenter
                        Slot { name: "site.cta" }
                    }
                    Row {
                        visible: !shell.wide
                        anchors.verticalCenter: parent.verticalCenter
                        Slot { name: "site.switcher.compact" }
                    }
                }
            }

            // Page area inside the window.
            Item {
                id: pageHost
                y: toolbar.height
                width: parent.width
                height: Math.max(0, parent.height - y)
                Slot { name: "site.page" }
            }
        }

        // Top 1 px inner specular highlight across the floating Mac window.
        Rectangle {
            objectName: "glassSpecular"
            visible: shell.wide
            z: 5
            x: 1
            y: 1
            width: Math.max(0, parent.width - 2)
            height: 1
            color: Qt.alpha(look.onCanvasStrong, look.dark ? 0.14 : 0.72)
            Accessible.ignored: true
        }
    }

    // Phone slide-in sidebar scrim and drawer.
    Rectangle {
        id: phoneScrim
        z: 7
        anchors.fill: parent
        visible: !shell.wide && (shell.menuOpen || opacity > 0)
        opacity: shell.menuOpen ? 1 : 0
        color: look.scrim

        Behavior on opacity {
            NumberAnimation {
                duration: shell.calm ? 0 : (shell.menuOpen ? 220 : 140)
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            Accessible.ignored: true
            onClicked: if (shell.site) shell.site.menuOpen = false
        }
    }

    Rectangle {
        id: phoneSheet
        objectName: "glassPhoneSheet"
        z: 8
        readonly property int sheetWidth: Math.min(304, Math.max(240, shell.width - 52))
        x: shell.menuOpen ? 0 : -sheetWidth - 12
        y: 0
        width: sheetWidth
        height: parent.height
        topRightRadius: 18
        bottomRightRadius: 18
        visible: !shell.wide && (shell.menuOpen || phoneScrim.opacity > 0)
        color: Qt.alpha(look.surface, look.dark ? 0.94 : 0.95)
        border.width: 1
        border.color: look.stageEdge
        Accessible.role: Accessible.Section
        Accessible.name: t`Menu`

        Behavior on x {
            NumberAnimation {
                duration: shell.calm ? 0 : (shell.menuOpen ? 240 : 150)
                easing.type: Easing.OutCubic
            }
        }

        Loader {
            anchors.fill: parent
            active: !shell.wide && (shell.menuOpen || phoneScrim.opacity > 0)
            sourceComponent: Component {
                Item {
                    anchors.fill: parent

                    // Sheet header with brand and close button.
                    Item {
                        id: sheetHead
                        width: parent.width
                        height: shell.toolbarHeight

                        Row {
                            x: 16
                            anchors.verticalCenter: parent.verticalCenter
                            Slot { name: "site.brand.small" }
                        }

                        GlassButton {
                            x: parent.width - width - 10
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            label: t`Close menu`
                            onPressed: if (shell.site) shell.site.menuOpen = false
                        }

                        Rectangle {
                            y: parent.height - 1
                            width: parent.width
                            height: 1
                            color: look.divider
                        }
                    }

                    Flickable {
                        y: sheetHead.height
                        width: parent.width
                        height: Math.max(0, parent.height - y)
                        contentWidth: width
                        contentHeight: sheetCol.implicitHeight + 36
                        clip: true

                        Column {
                            id: sheetCol
                            x: 18
                            y: 16
                            width: parent.width - 36
                            spacing: 18

                            Text {
                                text: t`SECTIONS`
                                color: look.textMuted
                                font.family: look.sans
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                                font.letterSpacing: 0.9
                            }

                            Column {
                                width: parent.width
                                Slot { name: "site.nav.large" }
                            }

                            Rectangle {
                                width: parent.width
                                height: 1
                                color: look.divider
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
    }
}
