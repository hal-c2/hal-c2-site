import Ljos.Ui
import Ljos.Core

// A document's pages, one under another: none, here.
Item {
    property unknown document: null
    readonly property int currentPage: 0

    function goToPage(page: int): void {}
}
