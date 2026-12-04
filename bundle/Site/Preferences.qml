import Ljos.Ui
import Ljos.Core
import Site
import "../site.ts" as S

// What the reader has chosen for this site: its colour scheme and
// whether it moves less. Each is kept for the next visit (scheme.js,
// motion.js); the shell only shows the choices.
Object {
    id: preferences

    // "system", "light" or "dark".
    readonly property string scheme: Theme.picked === "" ? "system" : Theme.picked
    readonly property bool dark: Theme.dark
    readonly property bool calm: Theme.calm

    // Whether the window is a desktop's.
    property bool wide: true

    readonly property list<S.SchemeChoice> schemes: [
        { name: "system", label: t`System` },
        { name: "light", label: t`Light` },
        { name: "dark", label: t`Dark` }
    ]

    function setScheme(name: string): void {
        Theme.pick(name === "system" ? "" : name);
    }
    function setCalm(wanted: bool): void {
        Theme.setCalm(wanted);
    }
}
