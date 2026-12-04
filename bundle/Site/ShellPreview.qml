import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "kinds.ts" as K

// HAL-C2 in a window on the page (LiveShell), and above it a choice of
// which of its shells runs there: DefaultShell or one of the example
// shells HAL-C2 ships. Choosing one only changes the window; the page
// around it keeps the site's own look.
Column {
    id: preview

    // The shell shown: an example's folder, or "" for DefaultShell.
    property string shell: ""
    // How tall the window is.
    property int windowHeight: 640
    signal picked(string shell)

    spacing: Theme.s

    readonly property list<K.Shown> shells: [
        { id: "", name: t`Default` },
        { id: "minimal", name: t`Minimal` },
        { id: "dashboard", name: t`Dashboard` },
        { id: "glass", name: t`Glass` },
        { id: "terminal", name: t`Terminal` },
        { id: "folders", name: t`Folders` }
    ]

    function pick(shell: string): void {
        preview.shell = shell;
        preview.picked(shell);
    }

    Flow {
        width: parent.width
        spacing: Theme.xs
        Accessible.role: Accessible.Grouping
        Accessible.name: t`Shell shown in the preview`

        Repeater {
            model: preview.shells

            Rectangle {
                id: chip
                required property K.Shown modelData
                readonly property bool current: preview.shell === modelData.id

                width: chipWords.implicitWidth + Theme.m + 4
                height: Theme.narrow ? Theme.target : 32
                radius: Theme.brackets ? 0 : height / 2
                fill: current ? Theme.accent
                    : chipArea.pressed ? Theme.surfacePressed
                    : chipArea.containsMouse ? Theme.surfaceHover : Theme.surfaceRaised
                border.color: chip.activeFocus ? Theme.focusRing : current ? Theme.accent : Theme.divider
                border.width: chip.activeFocus ? 2 : 1

                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.name
                Accessible.checkable: true
                Accessible.checked: current
                Accessible.onPressAction: () => preview.pick(chip.modelData.id)
                Keys.onPressed: (event) => {
                    if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
                        preview.pick(chip.modelData.id);
                        event.accepted = true;
                    }
                }

                Text {
                    id: chipWords
                    anchors.centerIn: parent
                    text: chip.modelData.name
                    color: chip.current ? Theme.textOnAccent : Theme.text
                    font.family: Theme.sans
                    font.size: Theme.captionSize + 1
                    font.weight: chip.current ? Font.DemiBold : Font.Medium
                    Accessible.ignored: true
                }

                PointerArea {
                    id: chipArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Cursor.PointingHand
                    Accessible.ignored: true
                    onClicked: preview.pick(chip.modelData.id)
                }
            }
        }
    }

    LiveShell {
        width: parent.width
        implicitHeight: preview.windowHeight
        shell: preview.shell
    }
}
