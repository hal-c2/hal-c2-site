import Ljos.Ui
import Ljos.Core
import Site

// One page of the site as its route shows it (Site/PageView.qml): the
// page's own module (later.js, its `source`), which the route has loaded by then, at
// the width the view gives it and as tall as it is.
Loader {
    id: frame

    property PageView view
    height: implicitHeight
    onLoaded: {
        item.wide = bind(() => frame.view.wide);
        // The whole width the page stands in, for a band that runs edge
        // to edge behind its column.
        item.room = bind(() => frame.view.width);
    }
}
