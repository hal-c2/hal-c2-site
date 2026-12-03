pragma Singleton
import QtQuick

// The band of the page the reader sees, in the window's terms, and word
// each time it moves: what waits to be seen (Rise) looks then.
QtObject {
    property real viewTop: 0
    property real viewBottom: 0
    signal moved()
}
