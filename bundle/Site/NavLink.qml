import Ljos.Ui
import Site
import "../nav.js" as Nav
import "../site.ts" as S

// One link of the shell: its words, and the page it names, `to`, from
// the site's root or as another site's address. Its role makes it the
// page's own link (an `a` whose address is `href`, named as
// `Accessible.name` says), so a reader can open it in a new tab, a
// crawler follows it with no script, and Tab reaches it; a plain press
// goes there as `Nav.go` does. The page the reader is on is the strong
// one. Given a width, its words wrap to it, and given a least height
// they stand in its middle, all of it the link. Given a router, a
// heading on the page shown is landed on in place (Router.follow).
Item {
    id: link

    property string label: ""
    property string accessibleName: ""
    property string to: "/"
    readonly property string href: Nav.at(Content.base, to)
    property bool current: false
    property int size: Theme.bodySize
    property int line: Theme.bodyLine
    property bool muted: false
    property int least: 0
    property S.MaybeRouter router: undefined

    function follow(): void {
        if (link.router !== undefined && S.given(link.router))
            link.router.follow(link.href);
        else
            Nav.go(link.href);
    }

    implicitWidth: words.implicitWidth
    implicitHeight: Math.max(words.implicitHeight, link.least)

    activeFocusOnTab: true
    Accessible.role: Accessible.Link
    Accessible.name: accessibleName.length > 0 ? accessibleName : label
    Accessible.selected: current
    Accessible.onPressAction: () => link.follow()
    Keys.onPressed: (event) => {
        if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
            link.follow();
            event.accepted = true;
        }
    }

    Rectangle {
        visible: link.activeFocus
        x: -6
        y: Math.max(0, (link.height - words.implicitHeight) / 2 - 4)
        width: link.width + 12
        height: Math.min(link.height, words.implicitHeight + 8)
        radius: Theme.radiusSmall
        fill: "transparent"
        border.width: 2
        border.color: Theme.focusRing
    }

    Text {
        id: words
        y: Math.max(0, (link.height - implicitHeight) / 2)
        width: link.width
        text: link.label
        color: link.current ? Theme.link : link.muted ? Theme.textMuted : Theme.text
        font.family: Theme.sans
        font.size: link.size
        font.weight: link.current ? Font.DemiBold : Font.Normal
        font.underline: area.containsMouse || link.activeFocus
        lineHeightMode: Text.FixedHeight
        lineHeight: link.line
        wrap: Text.Wrap
    }
    PointerArea {
        id: area
        anchors.fill: parent
        Accessible.ignored: true
        hoverEnabled: true
        cursorShape: Cursor.PointingHand
        onClicked: link.follow()
    }
}
