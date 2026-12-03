pragma Scripts: JavaScript
import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "../nav.js" as Nav

// One of the landing page's four pillar cards: index mark, optional
// badge (e.g. "New"), linked heading, concise description, and a quiet
// directional cue. Follows FeatureCard's elevation, hairline, and
// Terminal corner-bracket conventions.
Item {
    id: card

    property string mark: ""
    property string badge: ""
    property string title: ""
    property string body: ""
    property string href: ""
    property string actionLabel: t`Explore`

    readonly property int padding: Theme.l + Theme.xxs
    readonly property real contentHeight: words.implicitHeight + 2 * padding + (href !== "" ? Theme.m + footerCue.implicitHeight : 0)
    readonly property bool lifted: area.containsMouse

    signal followed(string href)

    height: contentHeight

    RectangularShadow {
        anchors.fill: face
        visible: Theme.shadowBlur > 0
        offset.y: card.lifted ? Theme.shadowY : Math.round(Theme.shadowY / 2)
        blur: card.lifted ? Theme.shadowBlur : Math.round(Theme.shadowBlur / 2)
        spread: -Math.round(Theme.shadowBlur / 4)
        radius: face.radius
        color: Theme.shadow
        opacity: card.lifted ? 1 : 0.5
        Accessible.ignored: true
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.moveSmall
                easing.type: Easing.OutCubic
            }
        }
    }

    Rectangle {
        id: face
        anchors.fill: parent
        radius: Theme.brackets ? 0 : Theme.radiusLarge
        fill: card.lifted ? Theme.surfaceRaised : Theme.surface
        border.color: Theme.brackets ? "transparent" : card.lifted ? Theme.border : Theme.divider
        border.width: 1
        Accessible.ignored: true
    }

    // Subtle top accent shimmer when hovered (skipped in Terminal brackets mode).
    Rectangle {
        visible: !Theme.brackets && card.lifted
        x: face.radius
        y: 0
        width: Math.max(0, Math.min(140, parent.width - 2 * face.radius))
        height: 2
        Accessible.ignored: true
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Theme.accent }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // Terminal corner brackets.
    Repeater {
        model: Theme.brackets ? 4 : 0
        Item {
            required property int index
            readonly property bool atRight: index % 2 === 1
            readonly property bool atBottom: index > 1
            x: atRight ? card.width - width : 0
            y: atBottom ? card.height - height : 0
            width: 14
            height: 14
            Accessible.ignored: true
            Rectangle {
                y: parent.atBottom ? parent.height - 2 : 0
                width: parent.width
                height: 2
                fill: card.lifted ? Theme.accent2 : Theme.accent
            }
            Rectangle {
                x: parent.atRight ? parent.width - 2 : 0
                width: 2
                height: parent.height
                fill: card.lifted ? Theme.accent2 : Theme.accent
            }
        }
    }

    PointerArea {
        id: area
        anchors.fill: parent
        enabled: card.href !== ""
        hoverEnabled: card.href !== ""
        cursorShape: card.href !== "" ? Cursor.PointingHand : Cursor.Arrow
        Accessible.ignored: true
        onClicked: card.followed(card.href)
    }

    Column {
        id: words
        x: card.padding
        y: card.padding
        width: parent.width - 2 * card.padding
        spacing: Theme.s

        // Top row: mono index mark, hairline rule, and optional badge pill.
        Item {
            width: parent.width
            height: Math.max(markWords.implicitHeight, badgePill.visible ? badgePill.height : 0) + Theme.xxs

            Text {
                id: markWords
                anchors.verticalCenter: parent.verticalCenter
                text: card.mark
                color: Theme.accent2Text
                font.family: Theme.mono
                font.size: Theme.captionSize + 1
                font.weight: Font.DemiBold
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.captionLine
                Accessible.ignored: true
            }
            Rectangle {
                x: markWords.implicitWidth + Theme.s
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, (badgePill.visible ? badgePill.x - Theme.s : parent.width) - x)
                height: 1
                fill: Theme.divider
                Accessible.ignored: true
            }
            Rectangle {
                id: badgePill
                visible: card.badge !== ""
                x: parent.width - width
                anchors.verticalCenter: parent.verticalCenter
                width: badgeText.implicitWidth + Theme.s + 4
                height: 22
                radius: Theme.brackets ? 0 : 11
                fill: Theme.surfaceRaised
                border.color: Theme.accent2
                border.width: 1

                Text {
                    id: badgeText
                    anchors.centerIn: parent
                    text: card.badge
                    color: Theme.accent2Text
                    font.family: Theme.mono
                    font.size: Theme.captionSize - 1
                    font.weight: Font.DemiBold
                }
            }
        }

        // Real anchor heading for SEO, keyboard tabbing, and no-JS fallback.
        Item {
            id: titleLink
            width: parent.width
            implicitHeight: Math.max(titleTxt.implicitHeight, card.href !== "" ? (Theme.narrow ? Theme.target : 24) : 0)
            height: implicitHeight
            readonly property string href: card.href !== "" ? Nav.at(Content.base, card.href) : ""
            activeFocusOnTab: card.href !== ""
            Accessible.role: card.href !== "" ? Accessible.Link : Accessible.NoRole
            Accessible.name: card.href !== "" ? card.title : ""
            Accessible.onPressAction: () => { if (card.href !== "") card.followed(card.href); }
            Keys.onPressed: (event) => {
                if (card.href !== "" && (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space)) {
                    card.followed(card.href);
                    event.accepted = true;
                }
            }

            Rectangle {
                visible: titleLink.activeFocus
                x: -4
                y: -2
                width: parent.width + 8
                height: parent.height + 4
                radius: Theme.radiusSmall
                fill: "transparent"
                border.width: 2
                border.color: Theme.focusRing
            }

            Text {
                id: titleTxt
                y: Math.max(0, (parent.height - implicitHeight) / 2)
                width: parent.width
                text: card.title
                color: (card.lifted || titleLink.activeFocus) && card.href !== "" ? Theme.link : Theme.onCanvasStrong
                font.family: Theme.sans
                font.size: Theme.titleSize - 1
                font.weight: Font.DemiBold
                font.letterSpacing: -0.2
                font.underline: card.href !== "" && (card.lifted || titleLink.activeFocus)
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.titleLine - 2
                wrap: Text.WordWrap
                readonly property int headingLevel: 3
                // A heading still, inside the link when there is one.
                Accessible.role: Accessible.Heading
            }
        }

        Text {
            width: parent.width
            text: card.body
            color: Theme.textMuted
            font.family: Theme.sans
            font.size: Theme.bodySize - 1
            lineHeightMode: Text.FixedHeight
            lineHeight: Theme.bodyLine - 2
            wrap: Text.WordWrap
        }
    }

    // Subtle footer cue pinned cleanly to the bottom padding edge.
    Text {
        id: footerCue
        visible: card.href !== ""
        x: card.padding
        y: card.height - card.padding - implicitHeight
        text: card.actionLabel + " →"
        color: card.lifted ? Theme.link : Theme.textMuted
        font.family: Theme.mono
        font.size: Theme.captionSize
        font.weight: Font.Medium
        Accessible.ignored: true
    }
}
