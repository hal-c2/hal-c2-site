import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "later.js" as Later

// Which shell frames the site: a button naming the one shown, and a
// popover with each shell and what it is. Picking one swaps the shell
// live (Main.qml): the page and what the reader did on it stay.
// The button is drawn as the header's others are; the popover is drawn
// with Ljós's own controls and comes the first time it is pressed
// (Site/ShellChoices.qml), so no page's first load carries them.
Rectangle {
    id: switcher

    property Preferences preferences
    // Shown with its words, or as an icon where a toolbar is tight.
    property bool compact: false
    // About to show the choices, drawn in Ljós's own controls (Main.qml
    // gives those the site's colours).
    signal choosing

    readonly property string shown: preferences !== null ? preferences.shown : "hal"
    readonly property string label: preferences !== null ? preferences.labelOf(shown) : ""
    // Whether its popover is open, as the popover says (`showing`).
    property bool opened: false
    // How many times it was pressed: the popover, once it comes, opens or
    // closes each time this changes (the first press asks for it, and the
    // popover opens as it comes).
    property int asks: 0

    function toggle(): void {
        if (choices.item !== null) {
            switcher.asks += 1;
        } else if (choices.status === Loader.Error) {
            // Its module did not come (a dropped connection): the press
            // asks for it again, as the first did.
            choices.setSource(Later.shellChoices);
        } else {
            switcher.choosing();
            switcher.asks += 1;
            choices.active = true;
        }
    }

    implicitWidth: switcher.compact ? Theme.target : row.implicitWidth + 2 * Theme.xs
    implicitHeight: Theme.target
    radius: Theme.radiusSmall
    fill: hit.pressed ? Theme.surfacePressed : hit.containsMouse || switcher.opened ? Theme.surfaceHover : "transparent"
    border.width: activeFocus ? 2 : 0
    border.color: Theme.focusRing

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    // Where its words show, the name holds them (a reader who says what
    // they see, "HAL", finds it); where only the icon does, the
    // name says what it is for.
    Accessible.name: switcher.compact || label === "" ? t`Switch shell` : t`Current shell: ${label}`
    Accessible.onPressAction: () => switcher.toggle()
    Keys.onPressed: (event) => {
        if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
            switcher.toggle();
            event.accepted = true;
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.xs

        // A window with a pane beside its page: what a shell is.
        Rectangle {
            Layout.alignment: Align.VCenter
            width: 18
            height: 16
            radius: 3
            fill: "transparent"
            border.width: 2
            border.color: Theme.text

            Rectangle {
                x: 6
                y: 2
                width: 2
                height: parent.height - 4
                fill: Theme.text
            }
        }
        Text {
            Layout.alignment: Align.VCenter
            visible: !switcher.compact
            text: switcher.label
            color: Theme.text
            font.family: Theme.sans
            font.size: Theme.captionSize + 1
            font.weight: Font.DemiBold
        }
        // It opens: a chevron, two strokes meeting below.
        Item {
            Layout.alignment: Align.VCenter
            visible: !switcher.compact
            width: 12
            height: 8

            Rectangle {
                x: 1
                y: 3
                width: 7
                height: 2
                radius: 1
                fill: Theme.textMuted
                rotation: 40
            }
            Rectangle {
                x: 4
                y: 3
                width: 7
                height: 2
                radius: 1
                fill: Theme.textMuted
                rotation: -40
            }
        }
    }

    // Under the button's own presses: the choices stand over the button
    // only as the item their popover opens beside.
    Loader {
        id: choices
        anchors.fill: parent
        active: false
        source: Later.shellChoices
        onLoaded: {
            item.preferences = bind(() => switcher.preferences);
            item.shown = bind(() => switcher.shown);
            item.asks = bind(() => switcher.asks);
        }
    }
    Connections {
        target: choices.item
        function onShowing(open: bool): void {
            switcher.opened = open;
        }
    }
    PointerArea {
        id: hit
        anchors.fill: parent
        hoverEnabled: true
        Accessible.ignored: true
        cursorShape: Cursor.PointingHand
        onClicked: switcher.toggle()
    }
}
