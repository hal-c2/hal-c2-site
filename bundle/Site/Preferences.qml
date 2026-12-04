import Ljos.Ui
import Ljos.Core
import Site
import "../shells.js" as Shells
import "../site.ts" as S

// What the reader has chosen for this site: its colour scheme, whether
// it moves less, and which shell it is shown in. Each is kept for the
// next visit (scheme.js, motion.js, shells.js); a shell only shows the
// choices and asks for another.
Object {
    id: preferences

    // "system", "light" or "dark".
    readonly property string scheme: Theme.picked === "" ? "system" : Theme.picked
    readonly property bool dark: Theme.dark
    readonly property bool calm: Theme.calm

    // The shell the reader picked, which is the one shown. Every page is
    // prerendered in the HAL shell, so `shell` is that until the page
    // has been taken over (Main.qml). `wide` is whether the window is a
    // desktop's.
    property string shell: "hal"
    property bool wide: true
    readonly property string shown: shell

    // Each of the site's shells is one of HAL-C2's own example shells
    // (apps/desktop-ljos/examples), wearing its theme.
    readonly property list<S.ShellChoice> shells: [
        { name: "hal", label: t`HAL-C2`, about: t`The default: calm, roomy, in HAL-C2's own colours.` },
        { name: "terminal", label: t`Terminal`, about: t`Tokyo Night and a status line, like the terminal example shell.` },
        { name: "glass", label: t`Glass`, about: t`A graphite window with a translucent sidebar, like the glass example shell.` },
        { name: "dashboard", label: t`Dashboard`, about: t`An icon rail and widgets in Rosé, like the dashboard example shell.` }
    ]
    readonly property list<S.SchemeChoice> schemes: [
        { name: "system", label: t`System` },
        { name: "light", label: t`Light` },
        { name: "dark", label: t`Dark` }
    ]

    function labelOf(name: string): string {
        return shells.find((one) => one.name === name)?.label ?? name;
    }

    function setScheme(name: string): void {
        Theme.pick(name === "system" ? "" : name);
    }
    function setCalm(wanted: bool): void {
        Theme.setCalm(wanted);
    }
    function setShell(name: string): void {
        if (!shells.some((one) => one.name === name))
            return;
        preferences.shell = name;
        Shells.keep(name);
    }
}
