import Ljos.Ui
import Ljos as L
import Site
import "../nav.js" as Nav

// One link of the shell to a page of the site: its words, and the route
// it names, `to`, from the site's root. It is a Ljós `Link`, so it is the
// page's own link (an `a` whose address is relative to the page it is
// on, named as `Accessible.name` says): a reader can open it in a new
// tab, a crawler follows it with no script, and Tab reaches it. A press,
// or Enter, goes there through Ljós's router. The page the reader is on
// is the strong one. Given a width, its words wrap to it, and given a
// least height they stand in its middle, all of it the link. A link to
// another site is an OutLink.
L.Link {
    id: link

    property string label: ""
    property string accessibleName: ""
    // Whether the reader is on its page: where Ljós's router is.
    property bool current: link.active
    property int size: Theme.bodySize
    property int line: Theme.bodyLine
    property bool muted: false
    property int least: 0

    function go(): void {
        Nav.go(Nav.at(Content.base, link.to));
    }

    to: "/"
    implicitWidth: words.implicitWidth
    implicitHeight: Math.max(words.implicitHeight, link.least)
    hoverEnabled: true

    activeFocusOnTab: true
    Accessible.name: accessibleName.length > 0 ? accessibleName : label
    Accessible.selected: current
    Accessible.onPressAction: () => link.go()
    Keys.onPressed: (event) => {
        if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
            link.go();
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
        font.underline: link.containsMouse || link.activeFocus
        lineHeightMode: Text.FixedHeight
        lineHeight: link.line
        wrap: Text.Wrap
    }
}
