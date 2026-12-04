import Ljos.Ui
import Ljos.Core
import Ljos as L
import Site
import "../nav.js" as Nav
import "../site.ts" as S

// Which page of the site is shown, and how a reader moves between them:
// the route, the places the header names, and following a link. Where
// the reader is, and the history of where they were, is Ljós's router's
// (`routes`, Site/PageView.qml), whose routes are the site's pages;
// this is what the site says of them, the same whichever shell shows
// the page (Shells/), so a shell only shows it and asks it to go.
Object {
    id: router

    // The route the build prerendered this page for, until Ljós's router
    // is at one.
    property string prerendered: "/"
    // Ljós's router, and the route it is at as the site names it (ending
    // in `/`, as each page's address does).
    property L.Router routes
    readonly property string route: S.given(routes) && routes.path !== "" ? (routes.path === "/" ? "/" : routes.path + "/") : prerendered
    // Where the page is read: the view whose scroll a reader's place is
    // (Site/PageView.qml).
    property PageView view

    // Every page of the site, in the order a shell lists them. `short`
    // is what a tight bar (a status line, an icon rail's tooltip) says;
    // `icon` names the glyph a shell may draw beside it (Site/Glyph.qml).
    readonly property list<S.Page> pages: [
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
    readonly property list<S.Link> all: pages.map((one) => ({ label: one.label, short: one.short, to: one.route, icon: one.icon, current: one.route === route }))
    readonly property list<S.Link> sections: all.filter((one) => one.to !== "/" && one.to !== "/download/")
    readonly property S.Link download: all[all.length - 1] ?? { label: "", short: "", to: "/download/", icon: "download", current: false }
    readonly property string github: Content.github
    // The route's name: a tab's words.
    readonly property string title: nameOf(route)

    // Said after each move to another page, so a shell closes what the
    // reader opened to get there (a menu).
    signal went

    function nameOf(to: string): string {
        return pages.find((one) => one.route === to)?.label ?? to;
    }
    // The title the tab says for a route, or nothing for one the site
    // has no page for (which is then loaded as any address is).
    function titleOf(to: string): string | undefined {
        if (to === "/")
            return t`HAL-C2 — the control plane for coding agents`;
        const found = pages.find((one) => one.route === to);
        return found === undefined ? undefined : found.label + Content.after;
    }

    // A route's address, as a link's `href` holds it.
    function address(to: string): string {
        return Nav.at(Content.base, to);
    }
    // Goes to a route of the site's, or another site's address.
    function go(to: string): void {
        Nav.go(Nav.at(Content.base, to));
    }
    function follow(href: string): void {
        Nav.go(href);
    }
    // Ljós's router goes to a page of the site's (`to` is its route and
    // a fragment); false for anything else, which the browser loads.
    function navigate(to: string): bool {
        const hash = to.indexOf("#");
        const route = hash < 0 ? to : to.slice(0, hash);
        if (!S.given(router.routes) || router.titleOf(route) === undefined)
            return false;
        router.routes.navigate(to);
        return true;
    }

    // Ljós's router showed a route: the tab says its title, and the page
    // is where the reader left it when they came back or forward to it,
    // else at the top, as a page the browser loads.
    function arrived(): void {
        router.went();
        // The router's own path: what is bound to it follows after.
        const path = S.given(router.routes) ? router.routes.path : "/";
        Nav.titled(router.titleOf(path === "/" ? "/" : path + "/"));
        const view = router.view;
        if (!S.given(view))
            return;
        const offset = Nav.left();
        if (offset !== undefined)
            view.restore(offset);
        else
            view.top();
    }

    function start(): void {
        Nav.through(Content.base, (to: string): bool => router.navigate(to));
    }
}
