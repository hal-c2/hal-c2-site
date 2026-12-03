pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Ljos.Core as LjosCore
import Site
import Shells
import Ljos.Blocks
import "nav.js" as Nav
import "shells.js" as Frames
import "Shells/later.js" as Later
import "Site/later.js" as SiteLater

// hal-c2.ai: the site's state and its pieces, and the shell that places
// them. Which page is shown is the `route` the build prerendered this
// HTML for; each route is its own page of HTML, and a link is a
// navigation to it.
//
// The state is blocks: the Router (where the reader is and how they
// move) and the Preferences (scheme, motion, shell), and the page itself
// (Site/PageView.qml). The pieces a shell shows (the name, where to go,
// the page, the reader's choices) are contributions to slots named
// `site.*`; the shell (Shells/) only says where each goes. That is
// HAL-C2's own design: its shell.qml is swapped live and the app's
// pieces move into the new one. So here too a shell is swapped live and
// the page and the reader's place on it stay: the page is made once,
// here, and moves into whichever shell is shown.
//
// Every page is written in the HAL shell, the one a reader with no
// script gets; another kept shell is put in once the page has been
// taken over (shells.js, assets/head.html).
Rectangle {
    id: main

    property string route: "/"
    property unknown page: null

    // Bound, not anchored: an anchor to the view an entry is mounted in
    // is settled as the page is made, before that parent stands, and a
    // prerender would write the page at no size at all.
    width: parent ? parent.width : 1440
    height: parent ? parent.height : 900
    fill: Theme.canvas

    // What a shell is given as `site`: the state, and what it may ask.
    readonly property unknown router: siteRouter
    readonly property unknown preferences: sitePreferences
    readonly property unknown theme: Theme
    // A phone's menu, open or not; a shell that has one shows it.
    property bool menuOpen: false
    // How long the page took to be taken over, in ms (-1 until it has):
    // what a status line says.
    property int hydratedIn: -1
    readonly property bool hydrated: hydratedIn >= 0
    // How far down the page the reader is: a shell's status line or
    // scroll gauge reads it.
    readonly property real pageOffset: pageView.contentY
    readonly property real pageLength: Math.max(1, pageView.contentHeight - pageView.height)

    // Where the page is put: the item the shown shell's `site.page` slot
    // holds. Null until a shell is in; the page stands in this item then.
    property unknown pageHost: null
    // The shell framing the page, by name.
    property string framed: "hal"
    // Called once the next shell is in, to let a swap's transition go.
    property unknown arrived: null
    // A kept shell is put in once the page has been taken over; the page
    // the head script held back is shown once it is (shells.js `shown`).
    property bool revealing: false
    // Which shell is in, by its name ("hal", "terminal", "glass",
    // "dashboard"): said on the page's root (shells.js `showing`), so a
    // stylesheet, a test or an agent driving the page knows what frames it.
    readonly property string showing: loader.item ? String(loader.item.objectName).replace(/Shell$/, "") : ""
    // The page dresses in the look of the shell that frames it (Theme
    // `shell`), and the HTML around it in that look's colours.
    onShowingChanged: {
        if (main.showing === "")
            return;
        Theme.shell = main.showing;
        Frames.showing(main.showing);
    }

    // What a shell keeps of its own (a collapsed sidebar, a widget's
    // tab), by its objectName: a shell made again on coming back to it
    // puts it back.
    property unknown shellStates: ({})
    function keep(name, state) {
        shellStates[name] = state;
    }
    function kept(name) {
        return shellStates[name] ?? null;
    }

    // The shell shown: as one view transition where the browser has
    // them (a rise, a brief flicker for Terminal, or with reduced motion
    // a crossfade), else faded in.
    function frame(name) {
        if (!main.hydrated || name === main.framed) {
            main.framed = name;
            return;
        }
        var moved = Frames.swap(() => {
            // Asked for again meanwhile: the later ask stands.
            if (sitePreferences.shown !== name)
                return false;
            pageView.hold();
            main.framed = name;
            return true;
        }, sitePreferences.calm ? "calm" : name === "terminal" ? "glitch" : "rich", (done) => {
            main.letGo();
            main.arrived = done;
        });
        if (!moved)
            fadeIn.armed = true;
    }

    Router {
        id: siteRouter
        route: main.route
        view: pageView
        onWent: main.menuOpen = false
    }
    Preferences {
        id: sitePreferences
        wide: main.width >= Theme.wideFrom
        // Set by the change, not by a Binding: every page would load
        // that type for this one property.
        onWideChanged: Theme.narrow = !sitePreferences.wide
        onShownChanged: main.frame(sitePreferences.shown)
    }

    Component.onCompleted: {
        SiteState.site = main;
        Theme.narrow = !sitePreferences.wide;
        siteRouter.start();
        Frames.whenHydrated((ms) => {
            main.hydratedIn = ms;
            var kept = Frames.picked();
            // The head's watchdog has shown the page as written already:
            // the reader is reading the HAL shell, which stays on this
            // page (the pick is still kept for the next).
            if (kept !== "" && kept !== sitePreferences.shell && !Frames.late()) {
                main.revealing = true;
                sitePreferences.shell = kept;
                Frames.whenLate(() => main.late());
            } else {
                main.settle();
            }
        });
    }

    // A swap waiting for its shell to come is let go: the browser shows
    // the page again (shells.js `swap`).
    function letGo() {
        var release = main.arrived;
        main.arrived = null;
        if (release)
            release();
    }
    // The page is the reader's: shown, its kept shell in.
    function settle() {
        Frames.shown();
    }
    // The head's watchdog showed the page while the kept shell was still
    // on its way: what the reader sees is the HAL shell, so the kept one
    // is not put over it, which would be the very jump the page was held
    // back to spare them.
    function late() {
        if (!main.revealing)
            return;
        main.letGo();
        fadeIn.armed = false;
        main.framed = "hal";
        sitePreferences.shell = "hal";
        main.revealing = false;
    }

    // Ljós's own controls draw in the site's colours (Site/ControlsLook.qml)
    // from the first time the site shows one: another shell, or the
    // shell choices. Once made it stays.
    property bool controlsShown: false
    readonly property bool framesControls: framed !== "hal"
    onFramesControlsChanged: if (framesControls) controlsShown = true
    Loader {
        active: main.controlsShown
        source: SiteLater.controlsLook
    }

    Keys.onEscapePressed: main.menuOpen = false

    // Past the shell to the page, the first stop for a keyboard. It stands
    // in a region of its own: a page holds a render for each size, so a
    // narrow one's skip link comes after the wide one's links, and axe
    // then takes it for content outside every landmark.
    Item {
        z: 10
        Accessible.role: Accessible.Section
        Accessible.name: t`Skip to content`

        Rectangle {
            id: skip
            x: Theme.s
            y: skip.activeFocus ? Theme.s : -height - Theme.s
            width: skipWords.implicitWidth + 2 * Theme.s
            height: 40
            radius: Theme.radiusSmall
            fill: Theme.surfaceRaised
            border.color: Theme.focusRing
            border.width: 2
            activeFocusOnTab: true
            readonly property string href: "#app"
            Accessible.role: Accessible.Link
            Accessible.name: skipWords.text
            Accessible.onPressAction: () => pageView.forceActiveFocus()
            Keys.onPressed: (event) => {
                if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
                    pageView.forceActiveFocus();
                    event.accepted = true;
                }
            }

            Text {
                id: skipWords
                anchors.centerIn: parent
                text: t`Skip to content`
                color: Theme.text
                font.family: Theme.sans
                font.size: Theme.bodySize
                Accessible.ignored: true
            }
        }
    }

    // The page, made once: it stands in the shell's `site.page` slot.
    PageView {
        id: pageView
        parent: main.pageHost ?? main
        router: siteRouter
        wide: sitePreferences.wide && pageView.width >= 720
        widest: loader.item && loader.item.pageWidest ? loader.item.pageWidest : Theme.pageWidth
    }

    // The pieces, by the slot each goes in. One that fills its place
    // takes its slot's parent's size; one that has its own (a link, a
    // button) stands in a row at that size.
    Contribution {
        slot: "site.page"
        delegate: Component {
            Item {
                id: host
                width: parent ? parent.width : 0
                height: parent ? parent.height : 0
                // The next shell's host takes the page before the last
                // one's goes, so the page is never out of the window.
                Component.onCompleted: main.pageHost = host
                Component.onDestruction: if (main.pageHost === host) main.pageHost = null
            }
        }
    }
    Contribution {
        slot: "site.brand"
        delegate: Component {
            Brand {
                route: siteRouter.route
                height: Theme.target
            }
        }
    }
    Contribution {
        slot: "site.brand.small"
        delegate: Component {
            Brand {
                route: siteRouter.route
                height: Theme.target
                logoHeight: 24
            }
        }
    }
    Contribution {
        slot: "site.mark"
        delegate: Component {
            Brand {
                route: siteRouter.route
                height: Theme.target
                logoHeight: 28
                markOnly: true
            }
        }
    }
    Contribution {
        slot: "site.nav"
        delegate: Component {
            Row {
                spacing: Theme.l

                Repeater {
                    model: siteRouter.sections

                    NavLink {
                        required property unknown modelData
                        Layout.alignment: Align.VCenter
                        label: modelData.label
                        to: modelData.to
                        current: modelData.current
                        size: Theme.uiSize + 1
                        line: Theme.uiLine
                    }
                }
            }
        }
    }
    Contribution {
        slot: "site.nav.large"
        delegate: Component {
            Column {
                spacing: Theme.narrow ? 0 : Theme.s

                Repeater {
                    model: siteRouter.all

                    NavLink {
                        required property unknown modelData
                        label: modelData.label
                        to: modelData.to
                        current: modelData.current
                        size: Theme.subtitleSize
                        line: Theme.subtitleLine
                        least: Theme.rowLeast
                    }
                }
            }
        }
    }
    Contribution {
        slot: "site.github"
        delegate: Component {
            GitHubMark {
                route: siteRouter.route
                to: siteRouter.github
            }
        }
    }
    Contribution {
        slot: "site.cta"
        delegate: Component {
            LinkButton {
                label: t`Download`
                href: siteRouter.download.to
                primary: true
                implicitHeight: 36
            }
        }
    }
    Contribution {
        slot: "site.switcher"
        delegate: Component {
            ShellSwitcher {
                preferences: sitePreferences
                onChoosing: main.controlsShown = true
            }
        }
    }
    Contribution {
        slot: "site.switcher.compact"
        delegate: Component {
            ShellSwitcher {
                compact: true
                preferences: sitePreferences
                onChoosing: main.controlsShown = true
            }
        }
    }
    Contribution {
        slot: "site.preferences"
        delegate: Component {
            Row {
                spacing: Theme.xxs

                MotionToggle {}
                ThemeToggle {}
            }
        }
    }
    Contribution {
        slot: "site.menu"
        delegate: Component {
            MenuButton {
                open: main.menuOpen
                onPressed: main.menuOpen = !main.menuOpen
            }
        }
    }

    // The shells the site ships. HAL, the one every page is written in,
    // is given the site here; the others come when first picked
    // (Shells/later.js) and are given it once they are in. Ljós on the
    // desktop takes a shell by its address alone.
    readonly property unknown hal: App.platform.os === "wasm" ? halShell : LjosCore.url("Shells/Hal.qml")
    Component {
        id: halShell
        Hal {
            site: main
        }
    }

    ShellLoader {
        id: loader
        width: main.width
        height: main.height
        source: main.framed === "terminal" ? Later.terminal : main.framed === "glass" ? Later.glass : main.framed === "dashboard" ? Later.dashboard : main.hal
        // A shell that does not come up gives way to the one every page
        // is written in.
        fallback: main.hal

        onItemChanged: {
            if (!loader.item)
                return;
            if ("site" in loader.item && loader.item.site !== main)
                loader.item.site = main;
            main.letGo();
            if (fadeIn.armed) {
                fadeIn.armed = false;
                fadeIn.target = loader.item;
                fadeIn.restart();
            }
            if (main.revealing) {
                main.revealing = false;
                LjosCore.later(main.settle);
            }
        }
    }

    // A browser without view transitions: the new shell fades in, as
    // with reduced motion; there is no picture of the last one to move.
    NumberAnimation {
        id: fadeIn
        property bool armed: false
        property: "opacity"
        from: 0
        to: 1
        duration: Theme.enterPanel
        easing.type: Easing.OutCubic
    }

    // Said once a swap is done, where a reader listens.
    Connections {
        target: sitePreferences
        function onShellChanged() {
            if (main.hydrated && !main.revealing) {
                var shell = sitePreferences.labelOf(sitePreferences.shell);
                Accessible.announce(t`Switched to ${shell}. Your place on the page is kept.`);
            }
        }
    }
}
