.pragma library
// Going to another page of the site. Each route is its own
// prerendered page, and each link of the shell is an `a` with the
// page's address (a Ljós `Link`, or an item whose role is a link), so
// a reader with no script, a crawler, a middle press and a press with
// a modifier all go by the address, as on any page. A plain press in a
// browser running the shell goes through Ljós's router (Site/PageView.qml):
// it shows the route in the shell it is already in and writes the
// address and the history, so the page is not fetched and started
// again. A library script, so the page's own globals are the browser's.
//
// The site names its routes from its own root ("/start/"), and the
// site may stand below the address's root (a project's github.io
// pages): such a route goes that far down. The base is the build's,
// written into the shell's `Content`, so a prerender writes the same
// addresses a browser does.

var root = "/";
// How the site goes to a route of its own (Ljós's router), whether it
// did: false for an address that is none of its pages.
var going = null;

// The address of what the site names from its root, at the base the
// site stands at; any other address (another site, a fragment) is as
// written.
function at(base, href) {
    var said = String(href);
    if (said.charAt(0) !== "/" || said.charAt(1) === "/")
        return said;
    return base.slice(0, -1) + said;
}

// Rich text whose links the site names from its root, at the base.
function linked(base, html) {
    return String(html).replace(/href="\/(?!\/)/g, 'href="' + base);
}

// The route an address of this site names, or null when it is not one
// of this site's: another origin, or outside the base.
function routeOf(url) {
    var location = globalThis.location;
    if (url.origin !== location.origin || url.search !== "" || url.pathname.indexOf(root) !== 0)
        return null;
    return "/" + url.pathname.slice(root.length);
}

// The site, standing in a browser, goes to its own routes with `go(to)`
// (a route and its fragment), which says whether it did. The browser
// is told the page keeps its own scroll: back and forward come to a
// page where the reader left it (`left`), as with the browser's own
// pages.
function through(base, go) {
    root = base;
    if (!globalThis.history || typeof globalThis.addEventListener !== "function")
        return;
    going = go;
    globalThis.history.scrollRestoration = "manual";
}

// Go to an address, as `at` writes it (the base already in it): a page
// of the site's through its router, any other as the browser goes.
function go(address) {
    var location = globalThis.location;
    if (!location)
        return;
    var url = new URL(address, location.href);
    var route = going ? routeOf(url) : null;
    if (route === null || !going(route + url.hash))
        location.href = url.href;
}

// How far down the page the entry the browser is at was left, or
// undefined for one never left (a page gone to anew).
function left() {
    var state = globalThis.history ? globalThis.history.state : null;
    return state && typeof state.offset === "number" ? state.offset : undefined;
}

// The page shown has come to rest `offset` down: its entry keeps that,
// beside what the router marked it with, so the page gone back to or
// loaded again is there. Kept as it stops, not as the page is left:
// what a page writes into its history as it is unloaded is not kept by
// every browser.
function keep(offset) {
    var history = globalThis.history;
    if (!going || !history)
        return;
    var state = history.state;
    var kept = {};
    if (state && typeof state === "object")
        for (var name in state)
            kept[name] = state[name];
    if (kept.offset === offset)
        return;
    kept.offset = offset;
    history.replaceState(kept, "");
}

// The tab says `title`, once a page is shown in place.
function titled(title) {
    if (going && title && globalThis.document)
        globalThis.document.title = title;
}

// A file named from the site's root ("/favicon.svg"), as the page at
// `route` reaches it: back up the route's depth, then down. Written so
// in the HTML the build makes, it stands below any base the site is
// put at, though the build names the base only once it has written the
// page.
function fromPage(route, href) {
    var depth = String(route).split("/").filter(function (part) { return part !== ""; }).length;
    var up = "";
    for (var i = 0; i < depth; ++i)
        up += "../";
    return up + href.slice(1);
}

// A picture in rich text: written into the HTML the build makes, it is
// drawn by the browser itself, before any script runs or where none
// does. An Image paints only once its page runs.
function picture(route, href, width, height, alt) {
    return "<img src=\"" + escape(fromPage(route, href)) + "\" width=\"" + Math.round(width) + "\" height=\"" + Math.round(height) + "\" alt=\"" + escape(alt) + "\">";
}

// Words put into rich text as words, never as markup.
function escape(text) {
    return String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

// A link as rich text: a real `<a href>`, so a crawler, "open in a
// new tab" and a screen reader's list of links all find it. Its address
// is as `at` writes it, the base already in it. Its colour is in its
// style, as rich text takes it: a Text's `linkColor` is for StyledText
// only, so without it Ljós on the desktop (and Qt) draws the link blue.
function anchor(address, label, underline, colour) {
    var tint = colour === undefined ? "" : ";color:" + String(colour);
    return "<a href=\"" + escape(address) + "\" style=\"text-decoration:" + (underline ? "underline" : "none") + tint + "\">" + escape(label) + "</a>";
}

// Puts `text` on the reader's clipboard, if the browser lets it (a page
// not served securely has none): whether it did.
function copy(text) {
    try {
        var nav = globalThis.navigator;
        if (nav && nav.clipboard && nav.clipboard.writeText) {
            nav.clipboard.writeText(text);
            return true;
        }
    } catch (e) {
        // No clipboard: nothing is copied.
    }
    return false;
}

// Whether this is a reader's browser, not the build writing the page:
// what only a reader's browser can run (a GPU view, wasm) is made in
// the browser, after the page it hydrates is the page the build wrote.
function inBrowser() {
    var agent = globalThis.navigator ? String(globalThis.navigator.userAgent) : "";
    return agent !== "" && agent.indexOf("ljos-web prerender") < 0;
}

