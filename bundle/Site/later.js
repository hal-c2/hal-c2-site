.pragma library
// Each page of the site, a module of its own, so no page's first load
// carries another's. In the browser each is a function giving import()
// of its module, the same each time it is asked for, so a loader is not
// given a new source on every read; it is `awaited`, so a page made at
// its route waits for it before it is written or taken over, and the
// page as written holds it all the same. Ljós on the desktop has no
// import() of a QML file yet, so there each is its file's address.
var browser = Qt.platform.os === "wasm";
// The address of a QML file beside this one, from its name without
// ".qml": the web compiler makes any QML file's name written out whole
// into an import of that file, which would put it in every first load.
var QML = ".qml";
function fileAt(name) { return Qt.resolvedUrl(name + QML); }
function awaited(load) {
    if (browser)
        load.awaited = true;
    return load;
}

var landing = awaited(browser ? function () { return import("./Landing.qml"); } : fileAt("Landing"));
var providers = awaited(browser ? function () { return import("./ProvidersPage.qml"); } : fileAt("ProvidersPage"));
var shells = awaited(browser ? function () { return import("./ShellsPage.qml"); } : fileAt("ShellsPage"));
var plugins = awaited(browser ? function () { return import("./PluginsPage.qml"); } : fileAt("PluginsPage"));
var flows = awaited(browser ? function () { return import("./FlowsPage.qml"); } : fileAt("FlowsPage"));
var download = awaited(browser ? function () { return import("./DownloadPage.qml"); } : fileAt("DownloadPage"));

// The page a route is, or "" for none.
function pageOf(route) {
    switch (route) {
    case "/": return landing;
    case "/providers/": return providers;
    case "/shells/": return shells;
    case "/plugins/": return plugins;
    case "/flows/": return flows;
    case "/download/": return download;
    }
    return "";
}

// Ljós's own controls in the site's colours (Site/ControlsLook.qml), and
// the shell switcher's popover drawn with them: each comes the first time
// it is wanted.
var shellChoices = browser ? function () { return import("./ShellChoices.qml"); } : fileAt("ShellChoices");
var controlsLook = browser ? function () { return import("./ControlsLook.qml"); } : fileAt("ControlsLook");
