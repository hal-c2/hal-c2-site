import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Ljos.Core as LjosCore
import Site
import "../nav.js" as Nav
import "later.js" as Later
import "../site.ts" as S
import "place.ts" as Place

// The page the reader is on and the footer under it, in the view that
// scrolls them. It is made once and moves from shell to shell (it is
// put in whichever `site.page` Slot the shell shown has), so what is on
// it, a running example and what the reader did in it, and where they
// are on it, are the reader's whatever frames the page.
Flickable {
    id: view

    property Router router
    property bool wide: true
    // How wide a page may grow: the shell's to say (the HAL shell's is
    // wider than a dashboard's middle column).
    property int widest: Theme.pageWidth
    readonly property int gutter: wide ? Theme.gutterWide : Theme.gutterCompact
    readonly property int measure: widest
    readonly property real offset: contentY

    width: parent !== null ? parent.width : 0
    height: parent !== null ? parent.height : 0

    contentWidth: width
    contentHeight: column.height
    clip: true

    // Once the page shown is laid out, so it is as tall as it was.
    function restore(offset: real): void {
        LjosCore.later(() => view.contentY = Math.max(0, Math.min(offset, view.contentHeight - view.height)));
    }
    function top(): void {
        view.contentY = 0;
    }

    // Where the reader is on the page, as a browser's scroll anchoring
    // keeps it: the block at the top of the view and how far into it.
    // When the page is laid out again at another width (a narrowed
    // window, a shell whose page is narrower), its blocks grow
    // taller or shorter, and the same
    // distance from the top is somewhere else; the reader is put back
    // in the block they were reading instead. The view itself, which is
    // in no block, while none is marked.
    property Item placeBlock: view
    property real placeInto: 0
    // While the page is being laid out again: its height changes as
    // each block takes the new width, and the reader is put back after
    // each change, not only after the first.
    property bool placing: false

    function mark(): void {
        const y = view.contentY;
        let at: Item | undefined = column;
        let found: Item = view;
        // Down to the outermost block at the view's top that fits in the
        // view: finer than the page's sections, coarse enough to be
        // laid out the same at any width (a demo, a paragraph).
        while (at !== undefined) {
            let next: Item | undefined = undefined;
            for (const kid of at.children) {
                if (!kid.visible || kid.height <= 0)
                    continue;
                const kidTop = Place.topOf(kid.mapToItem(column, 0, 0));
                if (kidTop <= y && y < kidTop + kid.height) {
                    next = kid;
                    break;
                }
            }
            if (next === undefined)
                break;
            found = next;
            at = next.height > view.height ? next : undefined;
        }
        view.placeBlock = found;
        view.placeInto = found !== view ? (y - Place.topOf(found.mapToItem(column, 0, 0))) / found.height : 0;
    }
    // Only while the marked block is still on the page: it may have
    // gone with the page it stood on.
    function placed(): bool {
        let up: Item = view.placeBlock;
        while (up !== null) {
            if (up === column)
                return true;
            up = up.parent;
        }
        return false;
    }
    function place(): void {
        const block = view.placeBlock;
        if (!view.placing || !placed())
            return;
        const to = Place.topOf(block.mapToItem(column, 0, 0)) + view.placeInto * block.height;
        view.contentY = Math.max(0, Math.min(to, view.contentHeight - view.height));
    }
    // Before another shell lays the page out: a scroll `keeping` still
    // waits on is where the reader is, not the place marked before it.
    function hold(): void {
        if (keeping.running && !view.placing)
            view.mark();
    }
    function reflowed(): void {
        if (!placed())
            return;
        view.placing = true;
        settling.restart();
        LjosCore.later(view.place);
    }
    onWidthChanged: reflowed()
    onMeasureChanged: reflowed()
    onGutterChanged: reflowed()
    Timer {
        id: settling
        interval: 300
        onTriggered: {
            view.placing = false;
            view.mark();
        }
    }

    // Where the reader leaves the page is kept once it is still.
    onContentYChanged: {
        keeping.restart();
        Viewing.moved();
    }
    onContentHeightChanged: {
        place();
        Viewing.moved();
    }
    // Where the view stands in the window, as another shell frames it.
    function seen(): void {
        const top = Place.topOf(view.mapToItem(undefined, 0, 0));
        Viewing.viewTop = top;
        Viewing.viewBottom = top + view.height;
        Viewing.moved();
    }
    onYChanged: seen()
    onHeightChanged: seen()
    onParentChanged: LjosCore.later(seen)
    Component.onCompleted: {
        // A web page: the wheel, the scrollbar, a finger and the keys scroll
        // it, a mouse drag does not. A drag that starts in a live example is
        // the example's (an orbit, a slider, a drop), never the page's.
        if ("acceptedButtons" in view)
            view.acceptedButtons = MouseButton.None;
        seen();
    }
    Timer {
        id: keeping
        interval: 250
        onTriggered: {
            if (!view.placing)
                view.mark();
            Nav.keep();
        }
    }

    Column {
        id: column
        width: view.width

        Item {
            width: 1
            height: view.wide ? Theme.xxl : Theme.xl
        }

        // The page's own content, between the shell above it and the
        // footer: the client area, which a reader is taken to as the
        // page's main landmark, named for the page. Only this route's page
        // is made, so the HTML the build writes for a route holds that page
        // and no other; each page is a module of its own (later.js), which
        // a page made at its route waits for before it is written or taken
        // over (an awaited source).
        Column {
            width: view.width
            Accessible.role: Accessible.Client
            Accessible.name: S.given(view.router) ? view.router.nameOf(pageLoader.route) : ""

            Loader {
                id: pageLoader
                readonly property string route: S.given(view.router) ? view.router.route : "/"
                onRouteChanged: view.placeBlock = view
                width: Math.min(view.measure, view.width - 2 * view.gutter)
                Layout.alignment: Align.HCenter
                source: Later.pageOf(route)
                onLoaded: {
                    item.wide = bind(() => view.wide);
                    // The whole width the page stands in, for a band that
                    // runs edge to edge behind its column.
                    item.room = bind(() => view.width);
                }
            }
        }

        Item {
            width: 1
            height: Theme.xxxl
        }
        Footer {
            width: view.width
            route: S.given(view.router) ? view.router.route : "/"
            gutter: view.gutter
            measure: view.measure
        }
    }
}
