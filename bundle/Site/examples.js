.pragma library
// HAL-C2's example shells (bundle/HalC2/Examples, copied unchanged), each
// a module of its own that comes the first time it is shown: a page's
// first load carries only HAL-C2's DefaultShell. In the browser each is a
// function giving import() of its shell.qml, the same each time it is
// asked for; Ljós on the desktop has no import() of a QML file yet, so
// there each is its file's address (written in parts: the web compiler
// makes any QML file's name written out whole into an import of it).
var browser = Qt.platform.os === "wasm";
var QML = ".qml";
function fileAt(name) { return Qt.resolvedUrl("../HalC2/Examples/" + name + "/shell" + QML); }

var minimal = browser ? function () { return import("../HalC2/Examples/minimal/shell.qml"); } : fileAt("minimal");
var dashboard = browser ? function () { return import("../HalC2/Examples/dashboard/shell.qml"); } : fileAt("dashboard");
var glass = browser ? function () { return import("../HalC2/Examples/glass/shell.qml"); } : fileAt("glass");
var terminal = browser ? function () { return import("../HalC2/Examples/terminal/shell.qml"); } : fileAt("terminal");
var folders = browser ? function () { return import("../HalC2/Examples/folders/shell.qml"); } : fileAt("folders");

// The source of the example shell in the folder `name`, or "" for none.
function source(name) {
    switch (name) {
    case "minimal": return minimal;
    case "dashboard": return dashboard;
    case "glass": return glass;
    case "terminal": return terminal;
    case "folders": return folders;
    }
    return "";
}
