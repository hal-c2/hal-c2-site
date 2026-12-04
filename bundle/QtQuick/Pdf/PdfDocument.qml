import Ljos.Core

// A PDF file, read: here never, so it has no pages.
Object {
    enum Status {
        Null,
        Loading,
        Ready,
        Unloading,
        Error
    }

    property url source: ""
    readonly property int status: PdfDocument.Null
    readonly property int pageCount: 0
}
