import QtQuick
import QtQuick.Effects
import Ljos.Core
import Ljos.Blocks
import Site

// Dashboard shell: warm light Rosé (and Rosé Dusk at night) built from
// rounded floating cards over a tinted floor. A slim icon rail on the
// left carries every route with hover tooltips and a settings button at
// the bottom; a top bar holds brand, switcher, preferences, and a
// Dashboard button that pulls a four-card widget drawer over the page
// (today, month calendar, this page's progress, and thread meters). On
// a phone the rail becomes a bottom tab bar and the drawer goes full
// screen.
Rectangle {
    id: shell
    objectName: "dashboardShell"

    property var site: null
    readonly property var router: site ? site.router : null
    readonly property bool wide: site ? site.preferences.wide : width >= 1000
    readonly property bool calm: site ? site.preferences.calm : false
    readonly property bool menuOpen: site ? site.menuOpen && !wide : false
    readonly property string route: router ? router.route : "/"
    readonly property string routeTitle: router ? router.nameOf(route) : ""
    readonly property var pages: router ? router.all : []
    readonly property int pageWidest: 1080
    readonly property int scrollPct: {
        if (!site)
            return 0;
        var len = Math.max(1, site.pageLength);
        return Math.max(0, Math.min(100, Math.round((site.pageOffset / len) * 100)));
    }

    property bool drawerOpen: false
    property bool settingsOpen: false
    property var clock: makeClock(new Date())

    readonly property int pad: wide ? 12 : 0
    readonly property int gap: 12
    readonly property int topHeight: wide ? 56 : 52
    readonly property int railWidth: 58
    readonly property int tabBarHeight: 58

    function pad2(n) {
        return n < 10 ? "0" + n : "" + n;
    }

    function isoWeek(date) {
        var utc = new Date(Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()));
        utc.setUTCDate(utc.getUTCDate() + 4 - (utc.getUTCDay() || 7));
        var yearStart = new Date(Date.UTC(utc.getUTCFullYear(), 0, 1));
        return Math.ceil(((utc - yearStart) / 86400000 + 1) / 7);
    }

    function makeClock(d) {
        var months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
        var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        var year = d.getFullYear();
        var month = d.getMonth();
        var day = d.getDate();
        var first = new Date(year, month, 1);
        var startOffset = (first.getDay() + 6) % 7;
        var start = new Date(year, month, 1 - startOffset);
        var cells = [];
        for (var i = 0; i < 42; i++) {
            var cur = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i);
            cells.push({
                day: cur.getDate(),
                inMonth: cur.getMonth() === month,
                today: cur.getMonth() === month && cur.getDate() === day
            });
        }
        return {
            dd: pad2(day),
            mm: pad2(month + 1),
            weekday: days[d.getDay()],
            week: isoWeek(d),
            time: pad2(d.getHours()) + ":" + pad2(d.getMinutes()),
            monthYear: months[month] + " " + year,
            cells: cells
        };
    }

    function toggleDrawer() {
        drawerOpen = !drawerOpen;
        if (drawerOpen) {
            settingsOpen = false;
            if (site && site.menuOpen)
                site.menuOpen = false;
            clock = makeClock(new Date());
            shell.forceActiveFocus();
        }
    }

    onSettingsOpenChanged: {
        if (settingsOpen)
            shell.forceActiveFocus();
    }

    onMenuOpenChanged: {
        if (menuOpen) {
            drawerOpen = false;
            settingsOpen = false;
            shell.forceActiveFocus();
        }
    }

    Connections {
        target: shell.router
        function onWent() {
            shell.drawerOpen = false;
            shell.settingsOpen = false;
        }
    }

    Timer {
        interval: 15000
        running: shell.drawerOpen
        repeat: true
        onTriggered: shell.clock = shell.makeClock(new Date())
    }

    Keys.onEscapePressed: {
        if (shell.drawerOpen)
            shell.drawerOpen = false;
        if (shell.settingsOpen)
            shell.settingsOpen = false;
        if (shell.menuOpen && shell.site)
            shell.site.menuOpen = false;
    }

    // Colours and type drawn solely from site.theme.
    QtObject {
        id: look
        readonly property bool dark: shell.site ? shell.site.theme.dark : false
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
        readonly property color accentHover: shell.site ? shell.site.theme.accentHover : "transparent"
        readonly property color textOnAccent: shell.site ? shell.site.theme.textOnAccent : "transparent"
        readonly property color text: shell.site ? shell.site.theme.text : "transparent"
        readonly property color textMuted: shell.site ? shell.site.theme.textMuted : "transparent"
        readonly property color accent2: shell.site ? shell.site.theme.accent2 : "transparent"
        readonly property color accent3: shell.site ? shell.site.theme.accent3 : "transparent"
        readonly property color stage: shell.site ? shell.site.theme.stage : "transparent"
        readonly property color stageEdge: shell.site ? shell.site.theme.stageEdge : "transparent"
        readonly property color shadow: shell.site ? shell.site.theme.shadow : "transparent"
        readonly property color scrim: shell.site ? shell.site.theme.scrim : "transparent"
        readonly property string sans: shell.site ? shell.site.theme.sans : "sans-serif"
        readonly property string mono: shell.site ? shell.site.theme.mono : "monospace"
    }

    // Reusable icon button for the left rail, with floating right-side tooltip.
    component RailIconButton: Item {
        id: railBtn
        property string iconName: ""
        property string label: ""
        property string tip: label
        property bool active: false
        property string to: ""
        readonly property string href: to !== "" && shell.router ? shell.router.address(to) : ""
        signal pressed

        width: 40
        height: 40
        activeFocusOnTab: true
        Accessible.role: to !== "" ? Accessible.Link : Accessible.Button
        Accessible.name: label
        Accessible.selected: active
        Accessible.onPressAction: () => railBtn.trigger()
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                railBtn.trigger();
                event.accepted = true;
            }
        }

        function trigger() {
            if (to !== "" && shell.router)
                shell.router.go(to);
            else
                railBtn.pressed();
        }

        Rectangle {
            anchors.fill: parent
            radius: 13
            color: railBtn.active ? look.accent : railArea.pressed ? look.surfacePressed : railArea.containsMouse ? look.surfaceSelected : "transparent"
            border.width: railBtn.activeFocus ? 2 : 0
            border.color: look.focusRing

            Behavior on color {
                ColorAnimation { duration: shell.calm ? 0 : 120 }
            }

            Glyph {
                anchors.centerIn: parent
                name: railBtn.iconName
                size: 18
                color: railBtn.active ? look.textOnAccent : railArea.containsMouse ? look.accent : look.textMuted
            }
        }

        MouseArea {
            id: railArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            Accessible.ignored: true
            onClicked: railBtn.trigger()
        }

        // Hover tooltip floating cleanly outside the rail.
        Rectangle {
            visible: railArea.containsMouse && railBtn.tip.length > 0
            z: 40
            x: parent.width + 14
            y: Math.round((parent.height - height) / 2)
            width: tipLabel.implicitWidth + 18
            height: 28
            radius: 9
            color: look.surfaceRaised
            border.width: 1
            border.color: look.divider
            Accessible.ignored: true

            RectangularShadow {
                anchors.fill: parent
                z: -1
                radius: 9
                blur: 14
                offset.y: 4
                color: look.shadow
            }

            Text {
                id: tipLabel
                anchors.centerIn: parent
                text: railBtn.tip
                color: look.text
                font.family: look.sans
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }
    }

    // Reusable rounded Rosé widget card for the drawer.
    component DashCard: Rectangle {
        radius: 18
        color: look.surface
        border.width: 1
        border.color: look.divider

        RectangularShadow {
            anchors.fill: parent
            z: -1
            radius: 18
            blur: 18
            offset.y: 6
            color: look.shadow
            Accessible.ignored: true
        }
    }

    // Vertical pill meter for the decorative Threads card.
    component ThreadMeter: Item {
        id: meter
        property int value: 0
        property int peak: 10
        property color tint: look.accent
        property string label: ""
        property bool open: false
        readonly property real ratio: open ? Math.max(0.14, Math.min(1, value / Math.max(1, peak))) : 0.08

        Item {
            id: trackWrap
            width: 14
            height: Math.max(40, parent.height - 40)
            x: Math.round((parent.width - width) / 2)
            y: 0

            Rectangle {
                anchors.fill: parent
                radius: 7
                color: look.surfaceHover
            }

            Rectangle {
                x: 0
                y: parent.height - height
                width: parent.width
                height: Math.max(14, Math.round(parent.height * meter.ratio))
                radius: 7
                color: meter.tint

                Behavior on height {
                    NumberAnimation {
                        duration: shell.calm ? 0 : (meter.open ? 420 : 140)
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        Text {
            y: trackWrap.height + 6
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "" + meter.value
            color: look.text
            font.family: look.sans
            font.pixelSize: 13
            font.weight: Font.Bold
        }

        Text {
            y: trackWrap.height + 24
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: meter.label
            color: look.textMuted
            font.family: look.sans
            font.pixelSize: 9
            font.weight: Font.DemiBold
            font.letterSpacing: 0.5
        }
    }

    width: parent ? parent.width : 1440
    height: parent ? parent.height : 900
    color: shell.wide ? look.stage : look.canvas

    // Warm Rosé gradient floor on desktop.
    Rectangle {
        visible: shell.wide
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: look.dark ? Qt.lighter(look.stage, 1.08) : Qt.lighter(look.stage, 1.02) }
            GradientStop { position: 1.0; color: look.dark ? Qt.darker(look.stage, 1.08) : Qt.darker(look.stage, 1.04) }
        }
        Accessible.ignored: true
    }

    // Top bar: rounded floating card on desktop, full-width header on phone.
    Rectangle {
        id: topCard
        z: 4
        x: shell.pad
        y: shell.pad
        width: Math.max(0, parent.width - 2 * shell.pad)
        height: shell.topHeight
        radius: shell.wide ? 18 : 0
        color: look.canvas
        border.width: shell.wide ? 1 : 0
        border.color: look.divider
        Accessible.role: Accessible.Section
        Accessible.name: "HAL-C2"

        RectangularShadow {
            visible: shell.wide
            anchors.fill: parent
            z: -1
            radius: 18
            blur: 20
            offset.y: 6
            color: look.shadow
            Accessible.ignored: true
        }

        // Bottom divider on phone.
        Rectangle {
            visible: !shell.wide
            y: parent.height - 1
            width: parent.width
            height: 1
            color: look.divider
        }

        // Left: brand + Dashboard drawer pill (desktop) or compact brand (phone).
        Row {
            x: shell.wide ? 16 : 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14

            Row {
                visible: shell.wide
                anchors.verticalCenter: parent.verticalCenter
                Slot { name: "site.brand" }
            }
            Row {
                visible: !shell.wide
                anchors.verticalCenter: parent.verticalCenter
                Slot { name: "site.brand.small" }
            }

            Rectangle {
                visible: shell.wide
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 22
                color: look.divider
            }

            // Dashboard drawer trigger button (desktop).
            Rectangle {
                id: dashButton
                visible: shell.wide
                anchors.verticalCenter: parent.verticalCenter
                width: dashBtnRow.implicitWidth + 24
                height: 36
                radius: 18
                color: shell.drawerOpen ? look.accent : dashBtnArea.pressed ? look.surfacePressed : dashBtnArea.containsMouse ? look.surfaceSelected : look.surfaceHover
                border.width: dashButton.activeFocus ? 2 : 1
                border.color: dashButton.activeFocus ? look.focusRing : shell.drawerOpen ? look.accent : look.divider
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: shell.drawerOpen ? t`Close dashboard` : t`Dashboard`
                Accessible.checkable: true
                Accessible.checked: shell.drawerOpen
                Accessible.onPressAction: () => shell.toggleDrawer()
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                        shell.toggleDrawer();
                        event.accepted = true;
                    }
                }

                Behavior on color {
                    ColorAnimation { duration: shell.calm ? 0 : 120 }
                }

                Row {
                    id: dashBtnRow
                    anchors.centerIn: parent
                    spacing: 7

                    Glyph {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "dashboard"
                        size: 15
                        color: shell.drawerOpen ? look.textOnAccent : look.accent
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: t`Dashboard`
                        color: shell.drawerOpen ? look.textOnAccent : look.text
                        font.family: look.sans
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                }

                MouseArea {
                    id: dashBtnArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.ignored: true
                    onClicked: shell.toggleDrawer()
                }
            }
        }

        // Right: switcher, preferences, GitHub, CTA (desktop) or widget + menu (phone).
        Row {
            x: parent.width - width - (shell.wide ? 12 : 8)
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

            // Phone widget drawer button.
            Rectangle {
                id: phoneDashBtn
                visible: !shell.wide
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                height: 40
                radius: 12
                color: shell.drawerOpen ? look.accent : phoneDashArea.pressed ? look.surfacePressed : phoneDashArea.containsMouse ? look.surfaceHover : look.surface
                border.width: phoneDashBtn.activeFocus ? 2 : 1
                border.color: phoneDashBtn.activeFocus ? look.focusRing : shell.drawerOpen ? look.accent : look.divider
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: shell.drawerOpen ? t`Close dashboard` : t`Dashboard`
                Accessible.onPressAction: () => shell.toggleDrawer()
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                        shell.toggleDrawer();
                        event.accepted = true;
                    }
                }

                Glyph {
                    anchors.centerIn: parent
                    name: "dashboard"
                    size: 18
                    color: shell.drawerOpen ? look.textOnAccent : look.accent
                }

                MouseArea {
                    id: phoneDashArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.ignored: true
                    onClicked: shell.toggleDrawer()
                }
            }

            Row {
                visible: !shell.wide
                anchors.verticalCenter: parent.verticalCenter
                Slot { name: "site.menu" }
            }
        }
    }

    // Desktop slim icon rail on the left (unclipped so tooltips float cleanly).
    Rectangle {
        id: railCard
        visible: shell.wide
        z: 5
        x: shell.pad
        y: shell.pad + shell.topHeight + shell.gap
        width: shell.railWidth
        height: Math.max(0, parent.height - y - shell.pad)
        radius: 20
        color: look.surface
        border.width: 1
        border.color: look.divider
        Accessible.role: Accessible.Section
        Accessible.name: t`Navigation`

        RectangularShadow {
            anchors.fill: parent
            z: -1
            radius: 20
            blur: 20
            offset.y: 6
            color: look.shadow
            Accessible.ignored: true
        }

        // Route icon buttons with hover tooltips.
        Column {
            x: Math.round((parent.width - 40) / 2)
            y: 10
            spacing: 6

            Repeater {
                model: shell.pages

                RailIconButton {
                    required property var modelData
                    iconName: modelData.icon
                    label: modelData.label
                    tip: modelData.label
                    to: modelData.to
                    active: modelData.current
                }
            }
        }

        // Bottom of rail: Settings button.
        Column {
            x: Math.round((parent.width - 40) / 2)
            y: parent.height - height - 10
            spacing: 8

            Rectangle {
                x: 11
                width: 18
                height: 1
                color: look.divider
            }

            RailIconButton {
                iconName: "settings"
                label: t`Settings`
                tip: t`Settings`
                active: shell.settingsOpen
                onPressed: {
                    shell.drawerOpen = false;
                    shell.settingsOpen = !shell.settingsOpen;
                }
            }
        }
    }

    // Click-away layer behind the Settings popover.
    MouseArea {
        z: 8
        anchors.fill: parent
        visible: shell.wide && shell.settingsOpen
        Accessible.ignored: true
        onClicked: shell.settingsOpen = false
    }

    // Desktop Settings popover anchored beside the bottom of the rail.
    Rectangle {
        id: settingsPopover
        visible: shell.wide && shell.settingsOpen
        z: 9
        x: railCard.x + railCard.width + 12
        y: Math.max(topCard.y + topCard.height + 12, parent.height - height - shell.pad)
        width: 248
        height: settingsCol.implicitHeight + 32
        radius: 18
        color: look.surfaceRaised
        border.width: 1
        border.color: look.divider
        Accessible.role: Accessible.Section
        Accessible.name: t`Settings`

        RectangularShadow {
            anchors.fill: parent
            z: -1
            radius: 18
            blur: 24
            offset.y: 8
            color: look.shadow
            Accessible.ignored: true
        }

        Column {
            id: settingsCol
            x: 16
            y: 16
            width: parent.width - 32
            spacing: 12

            Row {
                width: parent.width

                Text {
                    width: parent.width - 28
                    anchors.verticalCenter: parent.verticalCenter
                    text: t`Appearance & motion`
                    color: look.text
                    font.family: look.sans
                    font.pixelSize: 13
                    font.weight: Font.Bold
                }

                Rectangle {
                    id: closeSettingsBtn
                    width: 28
                    height: 28
                    radius: 9
                    color: closeSetArea.containsMouse ? look.surfaceHover : "transparent"
                    border.width: activeFocus ? 2 : 0
                    border.color: look.focusRing
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: t`Close settings`
                    Accessible.onPressAction: () => { shell.settingsOpen = false; }
                    Keys.onPressed: (event) => {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                            shell.settingsOpen = false;
                            event.accepted = true;
                        }
                    }

                    Glyph {
                        anchors.centerIn: parent
                        name: "close"
                        size: 14
                        color: look.textMuted
                    }

                    MouseArea {
                        id: closeSetArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        Accessible.ignored: true
                        onClicked: shell.settingsOpen = false
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: look.divider
            }

            Text {
                text: t`Scheme`
                color: look.textMuted
                font.family: look.sans
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            Row {
                spacing: 6

                Repeater {
                    model: [
                        { id: "light", label: t`Light` },
                        { id: "dark", label: t`Dark` },
                        { id: "system", label: t`System` }
                    ]

                    Rectangle {
                        id: schemeBtn
                        required property var modelData
                        readonly property bool chosen: shell.site && shell.site.preferences.scheme === modelData.id
                        width: 68
                        height: 30
                        radius: 10
                        color: chosen ? look.accent : schemeHit.containsMouse ? look.surfaceSelected : look.surfaceHover
                        border.width: activeFocus ? 2 : 0
                        border.color: look.focusRing
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData.label
                        Accessible.selected: chosen
                        Accessible.onPressAction: () => { if (shell.site) shell.site.preferences.setScheme(schemeBtn.modelData.id); }
                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                                if (shell.site)
                                    shell.site.preferences.setScheme(schemeBtn.modelData.id);
                                event.accepted = true;
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: schemeBtn.modelData.label
                            color: schemeBtn.chosen ? look.textOnAccent : look.text
                            font.family: look.sans
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: schemeHit
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            Accessible.ignored: true
                            onClicked: if (shell.site) shell.site.preferences.setScheme(schemeBtn.modelData.id)
                        }
                    }
                }
            }

            Text {
                text: t`Motion`
                color: look.textMuted
                font.family: look.sans
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            Row {
                spacing: 6

                Repeater {
                    model: [
                        { calm: false, label: t`Full` },
                        { calm: true, label: t`Reduced` }
                    ]

                    Rectangle {
                        id: motionBtn
                        required property var modelData
                        readonly property bool chosen: shell.calm === modelData.calm
                        width: 105
                        height: 30
                        radius: 10
                        color: chosen ? look.accent : calmHit.containsMouse ? look.surfaceSelected : look.surfaceHover
                        border.width: activeFocus ? 2 : 0
                        border.color: look.focusRing
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData.label
                        Accessible.selected: chosen
                        Accessible.onPressAction: () => { if (shell.site) shell.site.preferences.setCalm(motionBtn.modelData.calm); }
                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                                if (shell.site)
                                    shell.site.preferences.setCalm(motionBtn.modelData.calm);
                                event.accepted = true;
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: motionBtn.modelData.label
                            color: motionBtn.chosen ? look.textOnAccent : look.text
                            font.family: look.sans
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: calmHit
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            Accessible.ignored: true
                            onClicked: if (shell.site) shell.site.preferences.setCalm(motionBtn.modelData.calm)
                        }
                    }
                }
            }
        }
    }

    // Ambient shadow behind the main content card (placed as sibling so card clip never cuts it).
    RectangularShadow {
        visible: shell.wide
        z: 1
        x: surfaceCard.x
        y: surfaceCard.y
        width: surfaceCard.width
        height: surfaceCard.height
        radius: 20
        blur: 22
        offset.y: 6
        color: look.shadow
        Accessible.ignored: true
    }

    // Main content card: holds site.page and, on desktop, the widget drawer overlay.
    Rectangle {
        id: surfaceCard
        z: 2
        x: shell.wide ? shell.pad + shell.railWidth + shell.gap : 0
        y: shell.wide ? shell.pad + shell.topHeight + shell.gap : shell.topHeight
        width: shell.wide ? Math.max(0, parent.width - x - shell.pad) : parent.width
        height: shell.wide ? Math.max(0, parent.height - y - shell.pad) : Math.max(0, parent.height - shell.topHeight - shell.tabBarHeight)
        radius: shell.wide ? 20 : 0
        color: look.canvas
        border.width: shell.wide ? 1 : 0
        border.color: look.divider
        clip: true

        // The page itself, flush inside the rounded Rosé card.
        Item {
            anchors.fill: parent
            Slot { name: "site.page" }
        }

        // Desktop widget drawer scrim over the page card.
        Rectangle {
            id: desktopScrim
            z: 6
            anchors.fill: parent
            radius: shell.wide ? 20 : 0
            visible: shell.wide && (shell.drawerOpen || opacity > 0)
            opacity: shell.drawerOpen ? 1 : 0
            color: Qt.alpha(look.stage, look.dark ? 0.68 : 0.56)

            Behavior on opacity {
                NumberAnimation {
                    duration: shell.calm ? 0 : (shell.drawerOpen ? 200 : 140)
                    easing.type: Easing.OutCubic
                }
            }

            MouseArea {
                anchors.fill: parent
                Accessible.ignored: true
                onClicked: shell.drawerOpen = false
            }
        }

        // Desktop widget drawer sheet floating over the top of the page card.
        Rectangle {
            id: desktopDrawer
            z: 7
            readonly property int cols: width >= 920 ? 4 : 2
            readonly property int cardGap: 12
            readonly property int innerWidth: Math.max(240, width - 24)
            readonly property int cardWidth: Math.floor((innerWidth - (cols - 1) * cardGap) / cols)
            readonly property int cardHeight: 284

            visible: shell.wide && (shell.drawerOpen || opacity > 0)
            opacity: shell.drawerOpen ? 1 : 0
            width: Math.min(parent.width - 28, 1020)
            height: Math.min(parent.height - 28, (cols === 4 ? cardHeight : cardHeight * 2 + cardGap) + 24)
            x: Math.round((parent.width - width) / 2)
            y: shell.drawerOpen || shell.calm ? 14 : -4
            radius: 22
            color: look.stage
            border.width: 1
            border.color: look.divider
            Accessible.role: Accessible.Section
            Accessible.name: t`Dashboard widgets`

            Behavior on opacity {
                NumberAnimation {
                    duration: shell.calm ? 0 : (shell.drawerOpen ? 200 : 130)
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on y {
                NumberAnimation {
                    duration: shell.calm ? 0 : (shell.drawerOpen ? 260 : 150)
                    easing.type: Easing.OutCubic
                }
            }

            RectangularShadow {
                anchors.fill: parent
                z: -1
                radius: 22
                blur: 28
                offset.y: 10
                color: look.shadow
                Accessible.ignored: true
            }

            MouseArea {
                anchors.fill: parent
                Accessible.ignored: true
            }

            Flickable {
                anchors.fill: parent
                anchors.margins: 12
                contentWidth: width
                contentHeight: desktopCards.height
                clip: desktopCards.height > height

                Item {
                    id: desktopCards
                    width: parent.width
                    height: desktopDrawer.cols === 4 ? desktopDrawer.cardHeight : desktopDrawer.cardHeight * 2 + desktopDrawer.cardGap

                    // Card 1: Today (big numerals, weekday/week, live time).
                    DashCard {
                        x: 0
                        y: 0
                        width: desktopDrawer.cardWidth
                        height: desktopDrawer.cardHeight

                        Text {
                            x: 16
                            y: 14
                            text: t`TODAY`
                            color: look.textMuted
                            font.family: look.sans
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            font.letterSpacing: 0.9
                        }

                        Column {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: 6
                            spacing: 4

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: shell.clock.dd
                                color: look.accent
                                font.family: look.sans
                                font.pixelSize: 44
                                font.weight: Font.Bold
                                font.letterSpacing: -1
                            }

                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                spacing: 5

                                Repeater {
                                    model: 3
                                    Rectangle {
                                        width: 4
                                        height: 4
                                        radius: 2
                                        color: look.accent
                                    }
                                }
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: shell.clock.mm
                                color: look.accent
                                font.family: look.sans
                                font.pixelSize: 44
                                font.weight: Font.Bold
                                font.letterSpacing: -1
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: shell.clock.weekday + ", wk " + shell.clock.week
                                color: look.textMuted
                                font.family: look.sans
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: shell.clock.time
                                color: look.text
                                font.family: look.mono
                                font.pixelSize: 12
                            }
                        }
                    }

                    // Card 2: Small month calendar, today circled.
                    DashCard {
                        x: desktopDrawer.cardWidth + desktopDrawer.cardGap
                        y: 0
                        width: desktopDrawer.cardWidth
                        height: desktopDrawer.cardHeight

                        Text {
                            x: 14
                            y: 14
                            width: parent.width - 28
                            horizontalAlignment: Text.AlignHCenter
                            text: shell.clock.monthYear
                            color: look.accent
                            font.family: look.sans
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            font.letterSpacing: 0.4
                        }

                        Item {
                            x: 12
                            y: 42
                            width: parent.width - 24
                            height: parent.height - 54
                            readonly property real colW: width / 7
                            readonly property real rowH: (height - 20) / 6

                            Repeater {
                                model: ["M", "T", "W", "T", "F", "S", "S"]
                                Text {
                                    required property string modelData
                                    required property int index
                                    x: index * parent.colW
                                    y: 0
                                    width: parent.colW
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData
                                    color: look.textMuted
                                    font.family: look.sans
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                }
                            }

                            Repeater {
                                model: shell.clock.cells
                                Item {
                                    required property var modelData
                                    required property int index
                                    x: (index % 7) * parent.colW
                                    y: 20 + Math.floor(index / 7) * parent.rowH
                                    width: parent.colW
                                    height: parent.rowH

                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 24
                                        height: 24
                                        radius: 12
                                        color: look.accent
                                        visible: parent.modelData.today
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: "" + parent.modelData.day
                                        color: parent.modelData.today ? look.textOnAccent : parent.modelData.inMonth ? look.text : look.divider
                                        font.family: look.sans
                                        font.pixelSize: 11
                                        font.weight: parent.modelData.today ? Font.Bold : Font.Medium
                                    }
                                }
                            }
                        }
                    }

                    // Card 3: This page (route, reading progress, quick route jump).
                    DashCard {
                        x: desktopDrawer.cols === 4 ? 2 * (desktopDrawer.cardWidth + desktopDrawer.cardGap) : 0
                        y: desktopDrawer.cols === 4 ? 0 : desktopDrawer.cardHeight + desktopDrawer.cardGap
                        width: desktopDrawer.cardWidth
                        height: desktopDrawer.cardHeight

                        Column {
                            x: 16
                            y: 14
                            width: parent.width - 32
                            spacing: 10

                            Text {
                                text: t`THIS PAGE`
                                color: look.textMuted
                                font.family: look.sans
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                font.letterSpacing: 0.9
                            }

                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: shell.routeTitle
                                color: look.text
                                font.family: look.sans
                                font.pixelSize: 18
                                font.weight: Font.Bold
                            }

                            Rectangle {
                                width: Math.min(parent.width, routeChipText.implicitWidth + 18)
                                height: 24
                                radius: 12
                                color: look.surfaceHover

                                Text {
                                    id: routeChipText
                                    anchors.centerIn: parent
                                    text: shell.route
                                    color: look.accent
                                    font.family: look.mono
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }
                            }

                            Item {
                                width: parent.width
                                height: 32

                                Text {
                                    text: t`Reading progress`
                                    color: look.textMuted
                                    font.family: look.sans
                                    font.pixelSize: 11
                                }
                                Text {
                                    x: parent.width - width
                                    text: shell.scrollPct + "%"
                                    color: look.text
                                    font.family: look.mono
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                }
                                Rectangle {
                                    y: 20
                                    width: parent.width
                                    height: 8
                                    radius: 4
                                    color: look.surfaceHover

                                    Rectangle {
                                        width: Math.max(8, Math.round(parent.width * (shell.scrollPct / 100)))
                                        height: parent.height
                                        radius: 4
                                        color: look.accent
                                    }
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 1
                                color: look.divider
                            }

                            Flow {
                                width: parent.width
                                spacing: 6

                                Repeater {
                                    model: shell.pages

                                    Rectangle {
                                        id: jumpChip
                                        required property var modelData
                                        readonly property string href: shell.router ? shell.router.address(modelData.to) : ""
                                        width: jumpLbl.implicitWidth + 16
                                        height: 24
                                        radius: 12
                                        color: modelData.current ? look.accent : jumpHit.containsMouse ? look.surfaceSelected : look.surfaceHover
                                        border.width: activeFocus ? 2 : 0
                                        border.color: look.focusRing
                                        activeFocusOnTab: true
                                        Accessible.role: Accessible.Link
                                        Accessible.name: modelData.label
                                        Accessible.selected: modelData.current
                                        Accessible.onPressAction: () => {
                                            shell.drawerOpen = false;
                                            if (shell.router)
                                                shell.router.go(jumpChip.modelData.to);
                                        }
                                        Keys.onPressed: (event) => {
                                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                                                shell.drawerOpen = false;
                                                if (shell.router)
                                                    shell.router.go(jumpChip.modelData.to);
                                                event.accepted = true;
                                            }
                                        }

                                        Text {
                                            id: jumpLbl
                                            anchors.centerIn: parent
                                            text: jumpChip.modelData.short
                                            color: jumpChip.modelData.current ? look.textOnAccent : look.text
                                            font.family: look.sans
                                            font.pixelSize: 11
                                            font.weight: Font.DemiBold
                                        }

                                        MouseArea {
                                            id: jumpHit
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            Accessible.ignored: true
                                            onClicked: {
                                                shell.drawerOpen = false;
                                                if (shell.router)
                                                    shell.router.go(jumpChip.modelData.to);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Card 4: Threads meter card (decorative sample workspace telemetry).
                    DashCard {
                        x: desktopDrawer.cols === 4 ? 3 * (desktopDrawer.cardWidth + desktopDrawer.cardGap) : desktopDrawer.cardWidth + desktopDrawer.cardGap
                        y: desktopDrawer.cols === 4 ? 0 : desktopDrawer.cardHeight + desktopDrawer.cardGap
                        width: desktopDrawer.cardWidth
                        height: desktopDrawer.cardHeight

                        Text {
                            x: 16
                            y: 14
                            text: t`THREADS`
                            color: look.textMuted
                            font.family: look.sans
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            font.letterSpacing: 0.9
                        }

                        Text {
                            x: 16
                            y: 30
                            text: t`Sample workspace`
                            color: look.textMuted
                            font.family: look.sans
                            font.pixelSize: 11
                        }

                        Row {
                            x: 12
                            y: 58
                            width: parent.width - 24
                            height: parent.height - 72
                            readonly property real colW: width / 4

                            ThreadMeter {
                                width: parent.colW
                                height: parent.height
                                label: t`ACTIVE`
                                value: 4
                                peak: 9
                                tint: look.accent
                                open: shell.drawerOpen
                            }
                            ThreadMeter {
                                width: parent.colW
                                height: parent.height
                                label: t`WAIT`
                                value: 1
                                peak: 9
                                tint: look.accent3
                                open: shell.drawerOpen
                            }
                            ThreadMeter {
                                width: parent.colW
                                height: parent.height
                                label: t`SNOOZE`
                                value: 2
                                peak: 9
                                tint: look.textMuted
                                open: shell.drawerOpen
                            }
                            ThreadMeter {
                                width: parent.colW
                                height: parent.height
                                label: t`DONE`
                                value: 9
                                peak: 9
                                tint: look.accent2
                                open: shell.drawerOpen
                            }
                        }
                    }
                }
            }
        }
    }

    // Phone bottom tab bar: icon + short label for every route.
    Rectangle {
        id: bottomTabs
        visible: !shell.wide
        z: 4
        x: 0
        y: parent.height - shell.tabBarHeight
        width: parent.width
        height: shell.tabBarHeight
        color: look.surface
        Accessible.role: Accessible.Section
        Accessible.name: t`Navigation`

        Rectangle {
            width: parent.width
            height: 1
            color: look.divider
        }

        Row {
            anchors.fill: parent
            readonly property real tabW: shell.pages.length > 0 ? width / shell.pages.length : width

            Repeater {
                model: shell.pages

                Item {
                    id: tabItem
                    required property var modelData
                    readonly property string href: shell.router ? shell.router.address(modelData.to) : ""

                    width: parent.tabW
                    height: parent.height
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Link
                    Accessible.name: modelData.label
                    Accessible.selected: modelData.current
                    Accessible.onPressAction: () => { if (shell.router) shell.router.go(tabItem.modelData.to); }
                    Keys.onPressed: (event) => {
                        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                            if (shell.router)
                                shell.router.go(tabItem.modelData.to);
                            event.accepted = true;
                        }
                    }

                    Rectangle {
                        x: Math.round((parent.width - width) / 2)
                        y: 6
                        width: 44
                        height: 26
                        radius: 13
                        color: tabItem.modelData.current ? look.surfaceSelected : tabArea.containsMouse ? look.surfaceHover : "transparent"

                        Glyph {
                            anchors.centerIn: parent
                            name: tabItem.modelData.icon
                            size: 16
                            color: tabItem.modelData.current ? look.accent : look.textMuted
                        }
                    }

                    Text {
                        y: 35
                        width: parent.width - 4
                        x: 2
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: tabItem.modelData.short
                        color: tabItem.modelData.current ? look.accent : look.textMuted
                        font.family: look.sans
                        font.pixelSize: 10
                        font.weight: tabItem.modelData.current ? Font.Bold : Font.Medium
                    }

                    MouseArea {
                        id: tabArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        Accessible.ignored: true
                        onClicked: {
                            if (shell.site && shell.site.menuOpen)
                                shell.site.menuOpen = false;
                            if (shell.router)
                                shell.router.go(tabItem.modelData.to);
                        }
                    }
                }
            }
        }
    }

    // Phone menu overlay (between top bar and bottom tab bar).
    Rectangle {
        id: phoneMenu
        z: 6
        x: 0
        y: shell.topHeight + (shell.menuOpen || shell.calm ? 0 : -12)
        width: parent.width
        height: Math.max(0, parent.height - shell.topHeight - shell.tabBarHeight)
        visible: !shell.wide && (shell.menuOpen || opacity > 0)
        opacity: shell.menuOpen ? 1 : 0
        color: look.canvas
        Accessible.role: Accessible.Section
        Accessible.name: t`Menu`

        Behavior on opacity {
            NumberAnimation {
                duration: shell.calm ? 0 : (shell.menuOpen ? 220 : 120)
                easing.type: Easing.OutCubic
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: shell.calm ? 0 : (shell.menuOpen ? 220 : 120)
                easing.type: Easing.OutCubic
            }
        }

        Loader {
            anchors.fill: parent
            active: !shell.wide && (shell.menuOpen || phoneMenu.opacity > 0)
            sourceComponent: Component {
                Flickable {
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: phoneMenuCol.implicitHeight + 48
                    clip: true

                    Column {
                        id: phoneMenuCol
                        x: 20
                        y: 20
                        width: parent.width - 40
                        spacing: 20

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

    // Phone full-screen widget drawer.
    Rectangle {
        id: phoneDrawer
        z: 10
        x: 0
        y: shell.drawerOpen || shell.calm ? 0 : 20
        width: parent.width
        height: parent.height
        visible: !shell.wide && (shell.drawerOpen || opacity > 0)
        opacity: shell.drawerOpen ? 1 : 0
        color: look.stage
        Accessible.role: Accessible.Section
        Accessible.name: t`Dashboard widgets`

        Behavior on opacity {
            NumberAnimation {
                duration: shell.calm ? 0 : (shell.drawerOpen ? 200 : 120)
                easing.type: Easing.OutCubic
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: shell.calm ? 0 : (shell.drawerOpen ? 220 : 120)
                easing.type: Easing.OutCubic
            }
        }

        // Full-screen drawer header.
        Rectangle {
            id: phoneDrawerHead
            width: parent.width
            height: shell.topHeight
            color: look.canvas

            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                color: look.divider
            }

            Row {
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Glyph {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "dashboard"
                    size: 16
                    color: look.accent
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: t`Dashboard`
                    color: look.text
                    font.family: look.sans
                    font.pixelSize: 15
                    font.weight: Font.Bold
                }
            }

            Rectangle {
                id: phoneDrawerClose
                x: parent.width - width - 10
                anchors.verticalCenter: parent.verticalCenter
                width: 36
                height: 36
                radius: 12
                color: closeDrawerArea.pressed ? look.surfacePressed : closeDrawerArea.containsMouse ? look.surfaceHover : look.surface
                border.width: 1
                border.color: look.divider
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: t`Close dashboard`
                Accessible.onPressAction: () => { shell.drawerOpen = false; }
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                        shell.drawerOpen = false;
                        event.accepted = true;
                    }
                }

                Glyph {
                    anchors.centerIn: parent
                    name: "close"
                    size: 16
                    color: look.text
                }

                MouseArea {
                    id: closeDrawerArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    Accessible.ignored: true
                    onClicked: shell.drawerOpen = false
                }
            }
        }

        Flickable {
            y: phoneDrawerHead.height
            width: parent.width
            height: Math.max(0, parent.height - y)
            contentWidth: width
            contentHeight: phoneCardsCol.implicitHeight + 32
            clip: true

            Column {
                id: phoneCardsCol
                x: 14
                y: 14
                width: parent.width - 28
                spacing: 12

                // Card 1: Today.
                DashCard {
                    width: parent.width
                    height: 148

                    Text {
                        x: 16
                        y: 14
                        text: t`TODAY`
                        color: look.textMuted
                        font.family: look.sans
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        font.letterSpacing: 0.9
                    }

                    Row {
                        x: 16
                        y: 44
                        spacing: 18

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6

                            Text {
                                text: shell.clock.dd
                                color: look.accent
                                font.family: look.sans
                                font.pixelSize: 44
                                font.weight: Font.Bold
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "/"
                                color: look.divider
                                font.family: look.sans
                                font.pixelSize: 32
                                font.weight: Font.Light
                            }
                            Text {
                                text: shell.clock.mm
                                color: look.accent
                                font.family: look.sans
                                font.pixelSize: 44
                                font.weight: Font.Bold
                            }
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4

                            Text {
                                text: shell.clock.weekday + ", wk " + shell.clock.week
                                color: look.text
                                font.family: look.sans
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: shell.clock.time
                                color: look.textMuted
                                font.family: look.mono
                                font.pixelSize: 13
                            }
                        }
                    }
                }

                // Card 2: Month calendar.
                DashCard {
                    width: parent.width
                    height: 248

                    Text {
                        x: 16
                        y: 14
                        width: parent.width - 32
                        horizontalAlignment: Text.AlignHCenter
                        text: shell.clock.monthYear
                        color: look.accent
                        font.family: look.sans
                        font.pixelSize: 12
                        font.weight: Font.Bold
                    }

                    Item {
                        x: 14
                        y: 40
                        width: parent.width - 28
                        height: parent.height - 52
                        readonly property real colW: width / 7
                        readonly property real rowH: (height - 20) / 6

                        Repeater {
                            model: ["M", "T", "W", "T", "F", "S", "S"]
                            Text {
                                required property string modelData
                                required property int index
                                x: index * parent.colW
                                width: parent.colW
                                horizontalAlignment: Text.AlignHCenter
                                text: modelData
                                color: look.textMuted
                                font.family: look.sans
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                            }
                        }

                        Repeater {
                            model: shell.clock.cells
                            Item {
                                required property var modelData
                                required property int index
                                x: (index % 7) * parent.colW
                                y: 20 + Math.floor(index / 7) * parent.rowH
                                width: parent.colW
                                height: parent.rowH

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 24
                                    height: 24
                                    radius: 12
                                    color: look.accent
                                    visible: parent.modelData.today
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: "" + parent.modelData.day
                                    color: parent.modelData.today ? look.textOnAccent : parent.modelData.inMonth ? look.text : look.divider
                                    font.family: look.sans
                                    font.pixelSize: 11
                                    font.weight: parent.modelData.today ? Font.Bold : Font.Medium
                                }
                            }
                        }
                    }
                }

                // Card 3: This page.
                DashCard {
                    width: parent.width
                    height: 156

                    Column {
                        x: 16
                        y: 14
                        width: parent.width - 32
                        spacing: 10

                        Text {
                            text: t`THIS PAGE`
                            color: look.textMuted
                            font.family: look.sans
                            font.pixelSize: 10
                            font.weight: Font.Bold
                            font.letterSpacing: 0.9
                        }

                        Row {
                            spacing: 10

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: shell.routeTitle
                                color: look.text
                                font.family: look.sans
                                font.pixelSize: 17
                                font.weight: Font.Bold
                            }

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: phoneRouteTxt.implicitWidth + 16
                                height: 22
                                radius: 11
                                color: look.surfaceHover

                                Text {
                                    id: phoneRouteTxt
                                    anchors.centerIn: parent
                                    text: shell.route
                                    color: look.accent
                                    font.family: look.mono
                                    font.pixelSize: 11
                                }
                            }
                        }

                        Item {
                            width: parent.width
                            height: 32

                            Text {
                                text: t`Reading progress`
                                color: look.textMuted
                                font.family: look.sans
                                font.pixelSize: 11
                            }
                            Text {
                                x: parent.width - width
                                text: shell.scrollPct + "%"
                                color: look.text
                                font.family: look.mono
                                font.pixelSize: 11
                                font.weight: Font.Bold
                            }
                            Rectangle {
                                y: 20
                                width: parent.width
                                height: 8
                                radius: 4
                                color: look.surfaceHover

                                Rectangle {
                                    width: Math.max(8, Math.round(parent.width * (shell.scrollPct / 100)))
                                    height: parent.height
                                    radius: 4
                                    color: look.accent
                                }
                            }
                        }
                    }
                }

                // Card 4: Threads meter card.
                DashCard {
                    width: parent.width
                    height: 220

                    Text {
                        x: 16
                        y: 14
                        text: t`THREADS`
                        color: look.textMuted
                        font.family: look.sans
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        font.letterSpacing: 0.9
                    }

                    Text {
                        x: parent.width - width - 16
                        y: 14
                        text: t`Sample workspace`
                        color: look.textMuted
                        font.family: look.sans
                        font.pixelSize: 11
                    }

                    Row {
                        x: 16
                        y: 46
                        width: parent.width - 32
                        height: parent.height - 60
                        readonly property real colW: width / 4

                        ThreadMeter {
                            width: parent.colW
                            height: parent.height
                            label: t`ACTIVE`
                            value: 4
                            peak: 9
                            tint: look.accent
                            open: shell.drawerOpen
                        }
                        ThreadMeter {
                            width: parent.colW
                            height: parent.height
                            label: t`WAIT`
                            value: 1
                            peak: 9
                            tint: look.accent3
                            open: shell.drawerOpen
                        }
                        ThreadMeter {
                            width: parent.colW
                            height: parent.height
                            label: t`SNOOZE`
                            value: 2
                            peak: 9
                            tint: look.textMuted
                            open: shell.drawerOpen
                        }
                        ThreadMeter {
                            width: parent.colW
                            height: parent.height
                            label: t`DONE`
                            value: 9
                            peak: 9
                            tint: look.accent2
                            open: shell.drawerOpen
                        }
                    }
                }
            }
        }
    }
}
