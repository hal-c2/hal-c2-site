import Ljos.Ui
import Ljos.Core
import QtQuick as Q
import HalC2.Bricks
import HalC2.Shell as HalShell
import "examples.js" as Examples

// HAL-C2's own shell (bundle/HalC2/Bricks, copied unchanged), in a window
// the page holds, running against the site's stand-in controllers: its
// DefaultShell, or one of its example shells (bundle/HalC2/Examples) in
// that shell's theme file, as HAL-C2 loads a shell.qml.
Item {
    id: live

    // The example shell shown, by its folder's name; "" is DefaultShell.
    property string shell: ""

    implicitHeight: 560
    height: implicitHeight

    // The theme file read is the shown shell's (HalC2/Shell/Theme.qml), as
    // HAL-C2 reads the theme.json beside a shell.qml.
    onShellChanged: HalShell.Theme.shell = live.shell
    Component.onCompleted: HalShell.Theme.shell = live.shell

    Loader {
        id: stock
        active: live.shell === ""
        sourceComponent: Component {
            DefaultShell {}
        }
    }
    Loader {
        id: example
        active: live.shell !== ""
        source: Examples.source(live.shell)
    }

    Q.WindowContainer {
        anchors.fill: parent
        window: live.shell === "" ? stock.item : example.item
    }
}
