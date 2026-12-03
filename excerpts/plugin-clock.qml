import OpenTUI

Plugin {
    pluginId: "clock"

    property string now: new Date().toLocaleTimeString()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: now = new Date().toLocaleTimeString()
    }

    Contribution {
        slot: "statusbar"
        Text { text: now }
    }
}
