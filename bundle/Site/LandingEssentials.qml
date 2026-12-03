import QtQuick
import Site
import Ljos.Core

// Compact six-item grid of everyday HAL-C2 features: worktrees, PR
// wake-ups, collaborative browser, devices, scheduler, and Spaces.
// Kept light with open hairline-topped cells so it contrasts cleanly
// with the heavier pillar cards above and adapts to 3, 2, or 1 columns.
Item {
    id: essentials

    readonly property int columns: width >= 860 ? 3 : width >= 560 ? 2 : 1
    readonly property int colGap: Theme.xl
    readonly property int rowGap: Theme.xl
    readonly property real tileWidth: Math.floor((width - (columns - 1) * colGap) / columns)

    readonly property var items: [
        {
            icon: "worktrees",
            title: t`Git worktrees`,
            body: t`Give any thread its own branch and checkout, or send one prompt to several models in parallel.`
        },
        {
            icon: "prs",
            title: t`Pull requests`,
            body: t`Link PRs across GitHub, GitLab, Forgejo, and more. Threads wake on reviews, conflicts, or failed CI.`
        },
        {
            icon: "browser",
            title: t`Collaborative browser`,
            body: t`Agents drive the same live tabs you see, with device sizes, multi-device preview, and DevTools.`
        },
        {
            icon: "devices",
            title: t`Devices`,
            body: t`Keep a live iOS Simulator or Android Emulator beside the thread for direct agent inspection.`
        },
        {
            icon: "scheduler",
            title: t`Scheduler`,
            body: t`Run recurring agent work on an interval or time of day, and resume rate-limited threads at reset.`
        },
        {
            icon: "spaces",
            title: t`Spaces`,
            body: t`Shared pages for plans, notes, and research written with your agents — publish any page as a site.`
        }
    ]

    implicitHeight: grid.implicitHeight
    height: implicitHeight

    Grid {
        id: grid
        width: essentials.width
        columns: essentials.columns
        columnSpacing: essentials.colGap
        rowSpacing: essentials.rowGap

        Repeater {
            model: essentials.items

            Column {
                required property var modelData
                required property int index
                width: essentials.tileWidth
                spacing: Theme.s

                // Subtle hairline rule across the top with a short brand tick.
                Item {
                    width: parent.width
                    height: 1
                    Accessible.ignored: true

                    Rectangle {
                        anchors.fill: parent
                        color: Theme.divider
                    }
                    Rectangle {
                        width: 28
                        height: 1
                        color: index % 3 === 0 ? Theme.accent : index % 3 === 1 ? Theme.accent2 : Theme.accent3
                    }
                }

                Item { width: 1; height: 2 }

                Row {
                    width: parent.width
                    spacing: Theme.s

                    // Lightweight geometric icon drawn from Rectangle primitives.
                    Rectangle {
                        width: 28
                        height: 28
                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                        color: Theme.surfaceRaised
                        border.color: Theme.divider
                        border.width: 1
                        anchors.verticalCenter: parent.verticalCenter
                        Accessible.ignored: true

                        // 1. Worktrees: split trunk + two branch dots
                        Item {
                            visible: modelData.icon === "worktrees"
                            anchors.centerIn: parent
                            width: 14
                            height: 14
                            Rectangle { x: 2; y: 2; width: 2; height: 10; color: Theme.accent }
                            Rectangle { x: 2; y: 6; width: 8; height: 2; color: Theme.accent }
                            Rectangle { x: 9; y: 2; width: 4; height: 4; radius: Theme.brackets ? 0 : 2; color: Theme.accent2 }
                            Rectangle { x: 9; y: 9; width: 4; height: 4; radius: Theme.brackets ? 0 : 2; color: Theme.accent }
                        }

                        // 2. Pull requests: twin commits bridged
                        Item {
                            visible: modelData.icon === "prs"
                            anchors.centerIn: parent
                            width: 14
                            height: 14
                            Rectangle { x: 1; y: 5; width: 4; height: 4; radius: Theme.brackets ? 0 : 2; color: Theme.accent }
                            Rectangle { x: 5; y: 6; width: 4; height: 2; color: Theme.textMuted }
                            Rectangle { x: 9; y: 5; width: 4; height: 4; radius: Theme.brackets ? 0 : 2; color: Theme.accent3 }
                            Rectangle { x: 2; y: 1; width: 2; height: 4; color: Theme.accent; opacity: 0.6 }
                            Rectangle { x: 10; y: 9; width: 2; height: 4; color: Theme.accent3; opacity: 0.6 }
                        }

                        // 3. Collaborative browser: window frame + address bar
                        Item {
                            visible: modelData.icon === "browser"
                            anchors.centerIn: parent
                            width: 16
                            height: 12
                            Rectangle {
                                anchors.fill: parent
                                radius: Theme.brackets ? 0 : 2
                                color: "transparent"
                                border.color: Theme.accent
                                border.width: 1.5
                            }
                            Rectangle { x: 2; y: 4; width: 12; height: 1; color: Theme.divider }
                            Rectangle { x: 3; y: 2; width: 2; height: 1.5; color: Theme.accent2 }
                            Rectangle { x: 6; y: 2; width: 2; height: 1.5; color: Theme.accent3 }
                        }

                        // 4. Devices: phone/simulator outline
                        Item {
                            visible: modelData.icon === "devices"
                            anchors.centerIn: parent
                            width: 11
                            height: 16
                            Rectangle {
                                anchors.fill: parent
                                radius: Theme.brackets ? 0 : 2
                                color: "transparent"
                                border.color: Theme.accent3
                                border.width: 1.5
                            }
                            Rectangle { x: 3; y: 12; width: 5; height: 1.5; color: Theme.accent3 }
                        }

                        // 5. Scheduler: three cadence bars
                        Item {
                            visible: modelData.icon === "scheduler"
                            anchors.centerIn: parent
                            width: 14
                            height: 12
                            Rectangle { x: 1; y: 2; width: 12; height: 2; color: Theme.accent2 }
                            Rectangle { x: 1; y: 6; width: 8; height: 2; color: Theme.accent }
                            Rectangle { x: 1; y: 10; width: 10; height: 2; color: Theme.accent2; opacity: 0.7 }
                        }

                        // 6. Spaces: page with header & content lines
                        Item {
                            visible: modelData.icon === "spaces"
                            anchors.centerIn: parent
                            width: 14
                            height: 15
                            Rectangle {
                                anchors.fill: parent
                                radius: Theme.brackets ? 0 : 2
                                color: "transparent"
                                border.color: Theme.accent
                                border.width: 1.5
                            }
                            Rectangle { x: 3; y: 4; width: 8; height: 2; color: Theme.accent2 }
                            Rectangle { x: 3; y: 8; width: 8; height: 1.5; color: Theme.textMuted }
                            Rectangle { x: 3; y: 11; width: 5; height: 1.5; color: Theme.textMuted }
                        }
                    }

                    Text {
                        width: Math.max(0, parent.width - 28 - Theme.s)
                        text: modelData.title
                        color: Theme.onCanvasStrong
                        font.family: Theme.sans
                        font.pixelSize: Theme.bodySize
                        font.weight: Font.DemiBold
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine - 2
                        wrapMode: Text.WordWrap
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Text {
                    width: parent.width
                    text: modelData.body
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.captionSize + 1
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.captionLine + 2
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
