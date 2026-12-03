pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Layout
import Site

// What every page of the site is: a column as wide as the view gives it,
// told the view it scrolls in, whether the window is wide, and the whole
// width it stands in (`room`), for a band that runs edge to edge behind
// it. A page lays its sections out in `data`, top to bottom.
Column {
    id: page
    property unknown scroller: null
    property bool wide: !Theme.narrow
    property real room: width
    // How far the column stands in from the room's left edge: a band
    // that bleeds is put at -inset, room wide.
    readonly property real inset: Math.round((room - width) / 2)
    spacing: wide ? Theme.xxxl + Theme.xl : Theme.xxl + Theme.s
}
