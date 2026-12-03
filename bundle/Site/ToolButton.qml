import Ljos.Ui
import Ljos.Core
import Ljos.Layout

// A toolbar button: a word, keyboard and pointer alike, accent when primary.
Rectangle {
    id: button

    property string label: ""
    property string hint: ""
    property string accessibleName: ""
    property bool primary: false
    property bool on: false
    property bool available: true
    signal activated

    function press(): void {
        if (available)
            activated();
    }

    width: Math.max(row.implicitWidth + 20, height)
    height: Theme.narrow ? Theme.target : 32
    radius: Theme.brackets ? 0 : Theme.radiusSmall
    fill: primary ? (mouse.pressed ? Theme.accentPressed : mouse.containsMouse ? Theme.accentHover : Theme.accent) : on ? Theme.surfaceSelected : mouse.pressed ? Theme.surfacePressed : mouse.containsMouse ? Theme.surfaceHover : Theme.surface
    border.width: primary ? 0 : 1
    border.color: on ? Theme.accent : available ? Theme.border : Theme.divider
    Accessible.role: Accessible.Button
    Accessible.name: accessibleName.length > 0 ? accessibleName : label
    Accessible.description: hint
    activeFocusOnTab: true
    Accessible.onPressAction: () => button.press()
    Keys.onPressed: (event) => {
        if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
            button.press();
            event.accepted = true;
        }
    }

    Rectangle {
        visible: button.activeFocus
        x: -3
        y: -3
        width: parent.width + 6
        height: parent.height + 6
        radius: button.radius + 3
        fill: "transparent"
        border.width: 2
        border.color: Theme.focusRing
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: button.label
            color: button.primary ? Theme.textOnAccent : button.available ? Theme.text : Theme.textMuted
            font.family: Theme.sans
            font.size: Theme.captionSize
            font.weight: Font.DemiBold
        }

        Text {
            visible: button.hint.length > 0 && button.available && !Theme.narrow
            text: button.hint
            color: Theme.textMuted
            font.family: Theme.mono
            font.size: 10
            Layout.alignment: Align.VCenter
        }
    }

    PointerArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: button.available ? Cursor.PointingHand : Cursor.Arrow
        onClicked: button.press()
    }
}
