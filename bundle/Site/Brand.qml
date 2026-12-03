pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Site
import "../nav.js" as Nav

// The name, a link to the front page: HAL-C2's avatar and its logotype,
// in one link named for where it goes. Both are the brand's own files
// (assets/brand), never redrawn or set in a shell's type; the logotype
// has a deeper twin for light grounds, so its amber and blue still read.
// They are pictures in the page as written, so they stand before the
// page runs and where it never does (Nav.picture).
Item {
    id: home

    property string route: "/"
    // How tall the avatar is drawn; the logotype is drawn a little over
    // half of it, on its middle line. A thin bar asks for less.
    property int logoHeight: 30
    // Only the avatar, where a bar has no room for the word.
    property bool markOnly: false
    property string accessibleName: ""
    readonly property string href: Nav.at(Content.base, "/")
    readonly property int wordHeight: Math.round(logoHeight * 0.52)

    implicitWidth: avatar.width + (markOnly ? 0 : Theme.xs + Math.round(wordHeight * Theme.logoAspect))
    implicitHeight: Math.max(logoHeight, Theme.target)
    activeFocusOnTab: true
    Accessible.role: Accessible.Link
    Accessible.name: accessibleName.length > 0 ? accessibleName : t`HAL-C2, home`
    Accessible.onPressAction: () => Nav.go(home.href)
    Keys.onPressed: (event) => {
        if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
            Nav.go(home.href);
            event.accepted = true;
        }
    }

    Rectangle {
        visible: home.activeFocus
        x: -4
        y: 2
        width: parent.width + 8
        height: parent.height - 4
        radius: Theme.radiusSmall
        fill: "transparent"
        border.width: 2
        border.color: Theme.focusRing
    }

    Text {
        id: avatar
        height: home.logoHeight
        width: Math.round(height * Theme.avatarAspect)
        anchors.verticalCenter: parent.verticalCenter
        format: Text.RichText
        text: Nav.picture(home.route, "/brand/hal-c2-avatar.svg", width, height, "")
        Accessible.ignored: true
    }
    Text {
        visible: !home.markOnly && Theme.dark
        x: avatar.width + Theme.xs
        height: home.wordHeight
        width: Math.round(height * Theme.logoAspect)
        anchors.verticalCenter: parent.verticalCenter
        format: Text.RichText
        text: Nav.picture(home.route, "/brand/hal-c2-logotype.svg", width, height, "")
        Accessible.ignored: true
    }
    Text {
        visible: !home.markOnly && !Theme.dark
        x: avatar.width + Theme.xs
        height: home.wordHeight
        width: Math.round(height * Theme.logoAspect)
        anchors.verticalCenter: parent.verticalCenter
        format: Text.RichText
        text: Nav.picture(home.route, "/brand/hal-c2-logotype-light.svg", width, height, "")
        Accessible.ignored: true
    }
    PointerArea {
        anchors.fill: parent
        Accessible.ignored: true
        cursorShape: Cursor.PointingHand
        onClicked: Nav.go(home.href)
    }
}
