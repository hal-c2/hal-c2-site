.pragma library
// The shells a reader picks, each a module of its own that comes the
// first time it is picked: every page is written in the HAL shell, and a
// page's first load carries only that one. In the browser each is one
// function, the same each time it is asked for, so the loader is not
// given a new source on every read; on the desktop, its file's address.
var browser = Qt.platform.os === "wasm";
var QML = ".qml";
function fileAt(name) { return Qt.resolvedUrl(name + QML); }

var terminal = browser ? function () { return import("./Terminal.qml"); } : fileAt("Terminal");
var glass = browser ? function () { return import("./Glass.qml"); } : fileAt("Glass");
var dashboard = browser ? function () { return import("./Dashboard.qml"); } : fileAt("Dashboard");

// The source of the shell `framed` names, or `hal`'s (Main.qml's) for
// any other.
function source(framed, hal) {
    switch (framed) {
    case "terminal": return terminal;
    case "glass": return glass;
    case "dashboard": return dashboard;
    }
    return hal;
}
