pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Site
import "../nav.js" as Nav

// Which page of the site is shown, and how a reader moves between them:
// the route, the places the header names, and following a link. Its
// state is the same whichever shell shows the page (Shells/), so a
// shell only shows it and asks it to go.
Object {
    id: router

    // The route the build prerendered this page for, then the one shown.
    property string route: "/"
    // Where the page is read: the view whose scroll a reader's place is
    // (Site/PageView.qml).
    property unknown view: null

    // Every page of the site, in the order a shell lists them. `short`
    // is what a tight bar (a status line, an icon rail's tooltip) says;
    // `icon` names the glyph a shell may draw beside it (Site/Glyph.qml).
    readonly property unknown pages: [
        { route: "/", label: t`Home`, short: t`home`, icon: "home" },
        { route: "/providers/", label: t`Providers`, short: t`providers`, icon: "providers" },
        { route: "/shells/", label: t`Shells`, short: t`shells`, icon: "shells" },
        { route: "/plugins/", label: t`Plugins`, short: t`plugins`, icon: "plugins" },
        { route: "/flows/", label: t`Flows`, short: t`flows`, icon: "flows" },
        { route: "/download/", label: t`Download`, short: t`download`, icon: "download" }
    ]
    // Every page with which one the reader is in: what a rail or a tab
    // bar lists. `sections` are what a header names: neither home (the
    // name is its link) nor download (the header's own button).
    readonly property unknown all: pages.map((one) => ({ label: one.label, short: one.short, to: one.route, icon: one.icon, current: one.route === route }))
    readonly property unknown sections: all.filter((one) => one.to !== "/" && one.to !== "/download/")
    readonly property unknown download: all[all.length - 1]
    readonly property string github: Content.github
    // The route's name: a tab's words.
    readonly property string title: nameOf(route)

    // Said after each move to another page, so a shell closes what the
    // reader opened to get there (a menu).
    signal went

    function nameOf(to) {
        var found = pages.find((one) => one.route === to);
        return found ? found.label : to;
    }
    // The title the tab says for a route, or null for one the site has
    // no page for (which is then loaded as any address is).
    function titleOf(to) {
        if (to === "/")
            return t`HAL-C2 — the control plane for coding agents`;
        var found = pages.find((one) => one.route === to);
        return found ? found.label + Content.after : null;
    }

    // A route's address, as a link's `href` holds it.
    function address(to) {
        return Nav.at(Content.base, to);
    }
    // Goes to a route of the site's, or another site's address.
    function go(to) {
        Nav.go(Nav.at(Content.base, to));
    }
    function follow(href) {
        Nav.go(href);
    }

    // A route shown in place (Nav.follow): at `offset` when going back or
    // forward to it, else at the top, as a page the browser loads.
    function show(to, fragment, offset, reading) {
        if (to !== router.route)
            router.route = to;
        router.went();
        if (!router.view)
            return;
        if (typeof offset === "number")
            router.view.restore(offset);
        else
            router.view.top();
    }

    function start() {
        Nav.follow(Content.base, {
            title: (to) => router.titleOf(to),
            // No page reads anything beyond what it is built with.
            reading: (to) => null,
            page: () => null,
            show: (to, fragment, offset, reading) => router.show(to, fragment, offset, reading),
            offset: () => router.view ? router.view.offset : 0
        });
    }
}
