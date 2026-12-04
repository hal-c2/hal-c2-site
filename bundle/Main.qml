import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import Shells
import Ljos.Blocks
import "nav.js" as Nav
import "site.ts" as S

// hal-c2.ai: the site's state and its pieces, and the shell that places
// them. Which page is shown is Ljós's router's to say, starting at the
// `route` the build prerendered this HTML for; each route is its own
// page of HTML, and a link is a navigation to it.
//
// The state is blocks: the Router (where the reader is and how they
// move) and the Preferences (scheme, motion), and the page itself
// (Site/PageView.qml). The pieces the shell shows (the name, where to
// go, the page, the reader's choices) are contributions to slots named
// `site.*`; the shell (Shells/Hal.qml) only says where each goes, as
// HAL-C2's own shell.qml does.
Rectangle {
    id: main

    property string route: "/"

    // Bound, not anchored: an anchor to the view an entry is mounted in
    // is settled as the page is made, before that parent stands, and a
    // prerender would write the page at no size at all.
    width: parent !== null ? parent.width : 1440
    height: parent !== null ? parent.height : 900
    fill: Theme.canvas

    // What a shell is given as `site`: the state, and what it may ask.
    readonly property Router router: siteRouter
    readonly property Preferences preferences: sitePreferences
    readonly property Theme theme: Theme
    // A phone's menu, open or not; a shell that has one shows it.
    property bool menuOpen: false
    function closeMenu(): void {
        main.menuOpen = false;
    }
    // Where the page is put: the item the shell's `site.page` slot
    // holds; until the shell is in, this item itself.
    property Item pageHost: main

    Router {
        id: siteRouter
        prerendered: main.route
        routes: pageView.routes
        view: pageView
        onWent: main.menuOpen = false
    }
    Preferences {
        id: sitePreferences
        wide: main.width >= Theme.wideFrom
        // Set by the change, not by a Binding: every page would load
        // that type for this one property.
        onWideChanged: Theme.narrow = !sitePreferences.wide
    }

    Component.onCompleted: {
        SiteState.site = main;
        Theme.narrow = !sitePreferences.wide;
        siteRouter.start();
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
        parent: main.pageHost
        router: siteRouter
        wide: sitePreferences.wide && pageView.width >= 720
        widest: frame.pageWidest
    }

    // The pieces, by the slot each goes in. One that fills its place
    // takes its slot's parent's size; one that has its own (a link, a
    // button) stands in a row at that size.
    Contribution {
        slot: "site.page"
        delegate: Component {
            Item {
                id: host
                width: parent !== null ? parent.width : 0
                height: parent !== null ? parent.height : 0
                // The next shell's host takes the page before the last
                // one's goes, so the page is never out of the window.
                Component.onCompleted: main.pageHost = host
                Component.onDestruction: if (main.pageHost === host) main.pageHost = main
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
                        required property S.Link modelData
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
                        required property S.Link modelData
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

    // The shell: where each piece goes.
    Hal {
        id: frame
        site: main
        width: main.width
        height: main.height
    }
}
