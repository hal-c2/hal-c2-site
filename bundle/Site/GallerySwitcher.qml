import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "../tokens.js" as Tokens
import "../looks.ts" as Looks
import "../site.ts" as S
import "kinds.ts" as K

// "You're looking at one." — Four interactive shell tiles (HAL-C2, Terminal,
// Glass, Dashboard), each previewing its layout in its own tokens.js look
// and switching the live site shell on click.
Column {
    id: switcher

    property bool wide: true

    readonly property string currentShell: S.given(SiteState.site) ? SiteState.site.preferences.shell : "hal"
    readonly property int columns: wide ? 4 : 2
    readonly property int gap: wide ? Theme.m : Theme.s
    readonly property real tileWidth: Math.floor((width - (columns - 1) * gap) / columns)

    readonly property list<K.ShellTile> items: [
        {
            name: "hal",
            label: t`HAL-C2`,
            note: t`Calm, roomy, stock palette`
        },
        {
            name: "terminal",
            label: t`Terminal`,
            note: t`Tokyo Night, sharp & mono`
        },
        {
            name: "glass",
            label: t`Glass`,
            note: t`Graphite & frosted sidebar`
        },
        {
            name: "dashboard",
            label: t`Dashboard`,
            note: t`Rosé icon rail & widgets`
        }
    ]

    function pick(name: string): void {
        if (S.given(SiteState.site))
            SiteState.site.preferences.setShell(name);
    }

    function lookFor(name: string): Looks.Look {
        return Tokens.looks[name] ?? Tokens.looks.hal ?? Theme.look;
    }

    function paletteFor(name: string): Looks.Tone {
        const look = lookFor(name);
        return Theme.dark ? look.dark : look.light;
    }

    function radiusFor(name: string): number {
        return lookFor(name).shape.radius;
    }

    width: parent !== null ? parent.width : 800
    spacing: Theme.m

    Flow {
        id: grid
        width: switcher.width
        spacing: switcher.gap
        Accessible.role: Accessible.Grouping
        Accessible.name: t`Choose a shell for this site`

        Repeater {
            model: switcher.items

            Rectangle {
                id: tile
                required property K.ShellTile modelData
                readonly property bool selected: switcher.currentShell === modelData.name
                readonly property Looks.Tone pal: switcher.paletteFor(modelData.name)
                readonly property int r: switcher.radiusFor(modelData.name)

                width: switcher.tileWidth
                height: tileBody.implicitHeight + 2 * Theme.s
                radius: Theme.brackets ? 0 : Theme.radiusLarge
                fill: selected ? Theme.surfaceSelected
                    : hover.containsMouse ? Theme.surfaceHover : Theme.surface
                border.color: tile.activeFocus ? Theme.focusRing
                    : selected ? Theme.accent : Theme.divider
                border.width: tile.activeFocus || selected ? 2 : 1
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.label + " — " + modelData.note
                Accessible.checked: selected
                Accessible.onPressAction: switcher.pick(modelData.name)

                Keys.onReturnPressed: switcher.pick(modelData.name)
                Keys.onEnterPressed: switcher.pick(modelData.name)
                Keys.onSpacePressed: switcher.pick(modelData.name)

                Behavior on fill {
                    enabled: !Theme.calm
                    ColorAnimation { duration: 90 }
                }
                Behavior on border.color {
                    enabled: !Theme.calm
                    ColorAnimation { duration: 90 }
                }

                Column {
                    id: tileBody
                    x: Theme.s
                    y: Theme.s
                    width: Math.max(0, tile.width - 2 * Theme.s)
                    spacing: Theme.xs

                    GalleryMock {
                        width: parent.width
                        compact: true
                        kind: tile.modelData.name
                        bgCanvas: tile.pal.canvas
                        bgChrome: tile.pal.stage
                        bgSurface: tile.pal.surfaceRaised
                        bgSidebar: tile.pal.surface
                        lineColor: tile.pal.divider
                        inkColor: tile.pal.text
                        mutedColor: tile.pal.textMuted
                        accentColor: tile.pal.accent
                        accent2Color: tile.pal.accent2
                        accent3Color: tile.pal.accent3
                        cornerRadius: Math.min(8, tile.r)
                    }

                    Item {
                        width: parent.width
                        height: Math.max(titleText.implicitHeight, activeBadge.implicitHeight)

                        Text {
                            id: titleText
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.max(0, parent.width - (tile.selected ? activeBadge.width + Theme.xs : 0))
                            text: tile.modelData.label
                            format: Text.PlainText
                            color: Theme.text
                            font.family: Theme.sans
                            font.size: Theme.bodySize
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }

                        Rectangle {
                            id: activeBadge
                            visible: tile.selected
                            x: parent.width - width
                            anchors.verticalCenter: parent.verticalCenter
                            width: badgeText.implicitWidth + 12
                            height: 20
                            radius: Theme.brackets ? 0 : 10
                            fill: Theme.accent

                            Text {
                                id: badgeText
                                anchors.centerIn: parent
                                text: t`Active`
                                format: Text.PlainText
                                color: Theme.textOnAccent
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 2
                                font.weight: Font.Medium
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        text: tile.modelData.note
                        format: Text.PlainText
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.size: Theme.captionSize
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.captionLine
                        wrap: Text.Wrap
                    }
                }

                PointerArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Cursor.PointingHand
                    onClicked: switcher.pick(tile.modelData.name)
                }
            }
        }
    }
}
