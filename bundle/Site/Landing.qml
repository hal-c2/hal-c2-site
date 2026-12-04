import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "../nav.js" as Nav
import "../site.ts" as S
import "kinds.ts" as K

// The front page (`/`): hero with a live QML-drawn miniature of HAL-C2,
// provider strip, four pillars, interactive "This page is a shell too."
// switcher band, six everyday essentials, and a calm closing CTA.
PageBase {
    id: page

    readonly property bool heroBeside: page.wide && page.width >= 960
    readonly property int heroGap: Theme.xl
    readonly property int heroWordsWidth: heroBeside ? Math.round((page.width - heroGap) * 0.43) : page.width
    readonly property int heroMockWidth: heroBeside ? page.width - heroWordsWidth - heroGap : page.width

    readonly property string activeShell: S.given(SiteState.site) ? SiteState.site.preferences.shell : Theme.lookName
    readonly property list<S.ShellChoice> shellChoices: [
        { name: "hal", label: t`HAL-C2`, about: t`Calm, roomy, in HAL-C2's own colours.` },
        { name: "terminal", label: t`Terminal`, about: t`Tokyo Night, monospace type, and crisp square frames.` },
        { name: "glass", label: t`Glass`, about: t`Graphite surfaces with a translucent, cool palette.` },
        { name: "dashboard", label: t`Dashboard`, about: t`Warm Rosé surfaces shaped for status and widgets.` }
    ]
    readonly property S.ShellChoice activeShellMeta: {
        for (const choice of shellChoices) {
            if (choice.name === activeShell)
                return choice;
        }
        return shellChoices[0] ?? { name: "", label: "", about: "" };
    }

    readonly property list<K.Logo> providers: [
        { name: t`Claude Code`, icon: "/harnesses/claude-ai-icon.svg", w: 18, h: 18 },
        { name: t`Codex`, icon: "/harnesses/openai_dark.svg", w: 18, h: 18 },
        { name: t`Cursor`, icon: "/harnesses/cursor_light.svg", w: 16, h: 18 },
        { name: t`Grok Build`, icon: "/harnesses/grok-dark.svg", w: 18, h: 18 },
        { name: t`OpenCode`, icon: "/harnesses/opencode-dark.svg", w: 18, h: 18 },
        { name: t`Antigravity`, icon: "/harnesses/antigravity.png", w: 18, h: 18 }
    ]

    // -----------------------------------------------------------------
    // 1. Hero — above the fold, live QML miniature of HAL-C2 beside the
    //    headline on wide screens and stacked cleanly on narrow ones.
    Item {
        id: hero
        width: page.width
        implicitHeight: page.heroBeside
            ? Math.max(heroWords.y + heroWords.implicitHeight, heroVisual.implicitHeight)
            : heroWords.implicitHeight + Theme.xl + heroVisual.implicitHeight
        height: implicitHeight

        Column {
            id: heroWords
            x: 0
            y: page.heroBeside ? Math.max(0, Math.round((heroVisual.implicitHeight - heroWords.implicitHeight) / 2) - 6) : 0
            width: page.heroWordsWidth
            spacing: Theme.l

            // Calm eyebrow pill
            Rectangle {
                width: eyebrowRow.implicitWidth + Theme.m + 4
                height: 28
                radius: Theme.brackets ? 0 : 14
                fill: Theme.surfaceRaised
                border.color: Theme.divider
                border.width: 1

                Row {
                    id: eyebrowRow
                    anchors.centerIn: parent
                    spacing: Theme.xs

                    Rectangle {
                        width: 6
                        height: 6
                        radius: Theme.brackets ? 0 : 3
                        fill: Theme.accent2
                        Layout.alignment: Align.VCenter
                        Accessible.ignored: true
                    }
                    Text {
                        text: t`Open-source control plane`
                        color: Theme.text
                        font.family: Theme.mono
                        font.size: Theme.captionSize - 1
                        font.weight: Font.Medium
                        Layout.alignment: Align.VCenter
                    }
                }
            }

            Heading {
                width: parent.width
                level: "hero"
                wide: page.wide
                text: t`One place to run all your coding agents.`
            }

            Text {
                width: Math.min(parent.width, Theme.measure)
                text: t`Bring the subscriptions you already have and run them on your own machines. Switch providers mid-thread, delegate across models, and rewrite the desktop shell live.`
                color: Theme.textMuted
                font.family: Theme.sans
                font.size: page.wide ? Theme.subtitleSize : Theme.bodySize
                lineHeightMode: Text.FixedHeight
                lineHeight: page.wide ? Theme.subtitleLine : Theme.bodyLine
                wrap: Text.WordWrap
            }

            Flow {
                width: parent.width
                spacing: Theme.s
                topPadding: Theme.xxs

                LinkButton {
                    primary: true
                    label: t`Download`
                    accessibleName: t`Download HAL-C2`
                    href: "/download/"
                }
                LinkButton {
                    label: t`See it reshape itself`
                    href: "/shells/"
                }
            }
        }

        Column {
            id: heroVisual
            x: page.heroBeside ? page.heroWordsWidth + page.heroGap : 0
            y: page.heroBeside ? 0 : heroWords.implicitHeight + Theme.xl
            width: page.heroMockWidth
            spacing: Theme.s

            LandingAppMock {
                width: parent.width
                wide: page.wide
            }

            Text {
                width: parent.width
                leftPadding: page.wide ? Theme.xs : 0
                text: t`Live QML preview — click the composer chip to swap providers, or switch shells below.`
                color: Theme.textMuted
                font.family: Theme.sans
                font.size: Theme.captionSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Theme.captionLine
                wrap: Text.WordWrap
            }
        }
    }

    // -----------------------------------------------------------------
    // 2. Provider strip — harnesses & ACP Registry agents.
    Rise {
        Column {
            width: page.width
            spacing: Theme.l

            Rectangle {
                width: parent.width
                height: 1
                fill: Theme.divider
                Accessible.ignored: true
            }

            Column {
                width: parent.width
                spacing: Theme.m

                Text {
                    width: parent.width
                    text: t`Works with the subscriptions you already have`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.captionSize + 1
                    font.weight: Font.Medium
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.captionLine + 2
                    wrap: Text.WordWrap
                }

                Flow {
                    width: parent.width
                    spacing: Theme.s

                    Repeater {
                        model: page.providers

                        Rectangle {
                            required property K.Logo modelData
                            width: Math.min(page.width, provRow.implicitWidth + Theme.m + 4)
                            height: 40
                            radius: Theme.brackets ? 0 : Theme.radius
                            fill: Theme.surface
                            border.color: Theme.divider
                            border.width: 1

                            Row {
                                id: provRow
                                x: Theme.xs + 2
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Theme.xs + 2

                                // Dark-grounded icon tile guarantees crisp logo contrast in both light and dark schemes.
                                Rectangle {
                                    width: 26
                                    height: 26
                                    radius: Theme.brackets ? 0 : Theme.radiusSmall
                                    fill: Theme.dark ? Theme.surfaceRaised : Theme.onCanvasStrong
                                    border.color: Theme.dark ? Theme.divider : "transparent"
                                    border.width: Theme.dark ? 1 : 0
                                    Layout.alignment: Align.VCenter
                                    Accessible.ignored: true

                                    Text {
                                        anchors.centerIn: parent
                                        width: modelData.w
                                        height: modelData.h
                                        format: Text.RichText
                                        text: Nav.picture("/", modelData.icon, modelData.w, modelData.h, "")
                                        Accessible.ignored: true
                                    }
                                }

                                Text {
                                    text: modelData.name
                                    color: Theme.text
                                    font.family: Theme.sans
                                    font.size: Theme.captionSize + 1
                                    font.weight: Font.Medium
                                    Layout.alignment: Align.VCenter
                                }
                            }
                        }
                    }

                    // "+ any ACP Registry agent" badge linking to /providers/
                    Rectangle {
                        id: acpPill
                        width: Math.min(page.width, acpText.implicitWidth + Theme.m + 8)
                        height: 40
                        radius: Theme.brackets ? 0 : Theme.radius
                        fill: acpArea.pressed ? Theme.surfacePressed : acpArea.containsMouse ? Theme.surfaceHover : Theme.surfaceRaised
                        border.color: acpArea.containsMouse ? Theme.border : Theme.divider
                        border.width: 1

                        Text {
                            id: acpText
                            anchors.centerIn: parent
                            format: Text.RichText
                            text: Nav.anchor(Nav.at(Content.base, "/providers/"), t`+ any ACP Registry agent`, acpArea.containsMouse, color)
                            color: acpArea.containsMouse ? Theme.link : Theme.accent2Text
                            linkColor: color
                            font.family: Theme.mono
                            font.size: Theme.captionSize
                            font.weight: Font.Medium
                            onLinkActivated: (link) => Nav.go(link)
                        }

                        PointerArea {
                            id: acpArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Cursor.PointingHand
                            Accessible.ignored: true
                            onClicked: Nav.go(Nav.at(Content.base, "/providers/"))
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                fill: Theme.divider
                Accessible.ignored: true
            }
        }
    }

    // -----------------------------------------------------------------
    // 3. Four pillars — 2x2 grid on desktop, single column on phone.
    Rise {
        Column {
            width: page.width
            spacing: Theme.xl

            Column {
                width: Math.min(page.width, Theme.measure)
                spacing: Theme.s

                Heading {
                    width: parent.width
                    level: "display"
                    wide: page.wide
                    text: t`Built to bend to how you work`
                }

                Text {
                    width: parent.width
                    text: t`One control plane across providers, an interface you can edit live, plugins from UI to server, and typed flows.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: page.wide ? Theme.subtitleSize - 1 : Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: page.wide ? Theme.subtitleLine - 2 : Theme.bodyLine
                    wrap: Text.WordWrap
                }
            }

            Grid {
                id: pillarsGrid
                width: page.width
                columns: page.wide && page.width >= 660 ? 2 : 1
                columnSpacing: Theme.l
                rowSpacing: Theme.l

                readonly property real cardWidth: columns > 1
                    ? Math.floor((width - columnSpacing) / 2)
                    : width

                LandingPillarCard {
                    id: p1
                    width: pillarsGrid.cardWidth
                    height: pillarsGrid.columns > 1 ? Math.max(p1.contentHeight, p2.contentHeight) : p1.contentHeight
                    mark: "01"
                    title: t`Every provider, one thread`
                    body: t`Pick a provider and model per thread or per message. Switch mid-thread with an explicit context handoff, or let one agent delegate a task to another provider.`
                    href: "/providers/"
                    actionLabel: t`Providers`
                    onFollowed: (href) => Nav.go(Nav.at(Content.base, href))
                }

                LandingPillarCard {
                    id: p2
                    width: pillarsGrid.cardWidth
                    height: pillarsGrid.columns > 1 ? Math.max(p1.contentHeight, p2.contentHeight) : p2.contentHeight
                    mark: "02"
                    title: t`Shells you can rewrite`
                    body: t`The whole desktop interface is a QML file you own. Edit layouts and themes with live reload — if a change breaks, the built-in shell stays up while you fix it.`
                    href: "/shells/"
                    actionLabel: t`Shells`
                    onFollowed: (href) => Nav.go(Nav.at(Content.base, href))
                }

                LandingPillarCard {
                    id: p3
                    width: pillarsGrid.cardWidth
                    height: pillarsGrid.columns > 1 ? Math.max(p3.contentHeight, p4.contentHeight) : p3.contentHeight
                    mark: "03"
                    title: t`Plugins all the way down`
                    body: t`Drop in a single-file QML UI plugin that hot-reloads on save, or build a server plugin that adds pages, agent tools over MCP, and custom flow nodes.`
                    href: "/plugins/"
                    actionLabel: t`Plugins`
                    onFollowed: (href) => Nav.go(Nav.at(Content.base, href))
                }

                LandingPillarCard {
                    id: p4
                    width: pillarsGrid.cardWidth
                    height: pillarsGrid.columns > 1 ? Math.max(p3.contentHeight, p4.contentHeight) : p4.contentHeight
                    mark: "04"
                    badge: t`New`
                    title: t`Flows, now with a node editor`
                    body: t`Wire triggers, agents, and actions into typed node graphs on a Blender-style canvas. Every run records what each node did, on a schedule or as an agent tool.`
                    href: "/flows/"
                    actionLabel: t`Flows`
                    onFollowed: (href) => Nav.go(Nav.at(Content.base, href))
                }
            }
        }
    }

    // -----------------------------------------------------------------
    // 4. "This page is a shell too." — live interactive shell switcher.
    Rise {
        Item {
            id: shellBand
            width: page.width
            implicitHeight: shellBox.height
            height: implicitHeight

            readonly property int padX: page.wide ? Theme.xxl : Theme.l
            readonly property int padY: page.wide ? Theme.xxl : Theme.xl

            RectangularShadow {
                anchors.fill: shellBox
                visible: Theme.shadowBlur > 0
                offset.y: Math.round(Theme.shadowY / 2)
                blur: Math.round(Theme.shadowBlur * 0.7)
                spread: -Math.round(Theme.shadowBlur / 4)
                radius: shellBox.radius
                color: Theme.shadow
                opacity: 0.65
                Accessible.ignored: true
            }

            Rectangle {
                id: shellBox
                width: parent.width
                height: shellContent.implicitHeight + 2 * shellBand.padY
                radius: Theme.brackets ? 0 : Theme.radiusLarge
                fill: Theme.surface
                border.color: Theme.brackets ? Theme.accent : Theme.border
                border.width: 1
                clip: true

                Rectangle {
                    anchors.fill: parent
                    opacity: 0.75
                    Accessible.ignored: true
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.washStart }
                        GradientStop { position: 0.5; color: "transparent" }
                        GradientStop { position: 1.0; color: Theme.washEnd }
                    }
                }

                // Bright signature edge across the top.
                Rectangle {
                    width: Math.min(340, parent.width)
                    height: 2
                    Accessible.ignored: true
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.accent2 }
                        GradientStop { position: 0.5; color: Theme.accent }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                Column {
                    id: shellContent
                    x: shellBand.padX
                    y: shellBand.padY
                    width: parent.width - 2 * shellBand.padX
                    spacing: Theme.l

                    Column {
                        width: Math.min(parent.width, Theme.measure)
                        spacing: Theme.s

                        Text {
                            text: t`LIVE SHELL SWITCHER`
                            color: Theme.accent2Text
                            font.family: Theme.mono
                            font.size: Theme.captionSize - 1
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.0
                        }

                        Heading {
                            width: parent.width
                            level: "headline"
                            wide: page.wide
                            text: t`This page is a shell too.`
                        }

                        Text {
                            width: parent.width
                            text: t`Just like HAL-C2’s desktop app, this site separates the page from the shell around it. Pick a look below — or use the switcher in the header — and watch this page reframe live.`
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.size: Theme.bodySize
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.bodyLine
                            wrap: Text.WordWrap
                        }
                    }

                    // Four live shell buttons.
                    Flow {
                        width: parent.width
                        spacing: Theme.s

                        Repeater {
                            model: page.shellChoices

                            Rectangle {
                                id: choiceBtn
                                required property S.ShellChoice modelData
                                readonly property bool current: page.activeShell === modelData.name

                                width: btnRow.implicitWidth + Theme.l + 4
                                height: Theme.target
                                radius: Theme.brackets ? 0 : Theme.radius
                                fill: current
                                    ? Theme.accent
                                    : btnArea.pressed
                                        ? Theme.surfacePressed
                                        : btnArea.containsMouse
                                            ? Theme.surfaceHover
                                            : Theme.surfaceRaised
                                border.color: current ? Theme.accent : btnArea.containsMouse ? Theme.border : Theme.divider
                                border.width: 1

                                activeFocusOnTab: true
                                Accessible.role: Accessible.RadioButton
                                Accessible.name: modelData.label
                                Accessible.checkable: true
                                Accessible.checked: current
                                Accessible.onPressAction: () => {
                                    if (S.given(SiteState.site))
                                        SiteState.site.preferences.setShell(modelData.name);
                                }
                                Keys.onPressed: (event) => {
                                    if (event.key === Key.Return || event.key === Key.Enter || event.key === Key.Space) {
                                        if (S.given(SiteState.site))
                                            SiteState.site.preferences.setShell(modelData.name);
                                        event.accepted = true;
                                    }
                                }

                                Row {
                                    id: btnRow
                                    anchors.centerIn: parent
                                    spacing: Theme.xs

                                    Rectangle {
                                        visible: choiceBtn.current
                                        width: 6
                                        height: 6
                                        radius: Theme.brackets ? 0 : 3
                                        fill: Theme.textOnAccent
                                        Layout.alignment: Align.VCenter
                                        Accessible.ignored: true
                                    }
                                    Text {
                                        text: modelData.label
                                        color: choiceBtn.current ? Theme.textOnAccent : Theme.text
                                        font.family: Theme.sans
                                        font.size: Theme.captionSize + 1
                                        font.weight: choiceBtn.current ? Font.DemiBold : Font.Medium
                                        Layout.alignment: Align.VCenter
                                    }
                                }

                                PointerArea {
                                    id: btnArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Cursor.PointingHand
                                    Accessible.ignored: true
                                    onClicked: {
                                        if (S.given(SiteState.site))
                                            SiteState.site.preferences.setShell(modelData.name);
                                    }
                                }
                            }
                        }
                    }

                    // Active shell description + link to /shells/
                    Flow {
                        width: parent.width
                        spacing: Theme.m

                        Text {
                            width: Math.min(implicitWidth, parent.width)
                            text: page.activeShellMeta.label + ": " + page.activeShellMeta.about
                            color: Theme.textMuted
                            font.family: Theme.mono
                            font.size: Theme.captionSize
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.captionLine
                            wrap: Text.WordWrap
                        }

                        Text {
                            format: Text.RichText
                            text: Nav.anchor(Nav.at(Content.base, "/shells/"), t`How shells work →`, shellMoreArea.containsMouse, color)
                            color: Theme.link
                            linkColor: color
                            font.family: Theme.mono
                            font.size: Theme.captionSize
                            font.weight: Font.Medium
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.captionLine
                            onLinkActivated: (link) => Nav.go(link)

                            PointerArea {
                                id: shellMoreArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Cursor.PointingHand
                                Accessible.ignored: true
                                onClicked: Nav.go(Nav.at(Content.base, "/shells/"))
                            }
                        }
                    }
                }
            }
        }
    }

    // -----------------------------------------------------------------
    // 5. Everyday essentials — compact six-item grid.
    Rise {
        Column {
            width: page.width
            spacing: Theme.xl

            Column {
                width: Math.min(page.width, Theme.measure)
                spacing: Theme.s

                Heading {
                    width: parent.width
                    level: "headline"
                    wide: page.wide
                    text: t`Everyday essentials`
                }

                Text {
                    width: parent.width
                    text: t`The workflows you reach for across every session, built straight into the server and desktop.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrap: Text.WordWrap
                }
            }

            LandingEssentials {
                width: parent.width
            }
        }
    }

    // -----------------------------------------------------------------
    // 6. Closing CTA — Download + GitHub + honest early-stage note.
    Rise {
        Rectangle {
            id: closingBox
            width: page.width
            height: closingCol.implicitHeight + 2 * (page.wide ? Theme.xxl : Theme.xl)
            radius: Theme.brackets ? 0 : Theme.radiusLarge
            fill: Theme.surface
            border.color: Theme.brackets ? Theme.accent : Theme.border
            border.width: 1
            clip: true

            Rectangle {
                width: parent.width
                height: 2
                Accessible.ignored: true
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Theme.accent2 }
                    GradientStop { position: 0.45; color: Theme.accent }
                    GradientStop { position: 0.85; color: Theme.accent3 }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }

            Column {
                id: closingCol
                x: page.wide ? Theme.xxl : Theme.l
                y: page.wide ? Theme.xxl : Theme.xl
                width: parent.width - 2 * x
                spacing: Theme.l

                Column {
                    width: Math.min(parent.width, Theme.measure)
                    spacing: Theme.s

                    Heading {
                        width: parent.width
                        level: "headline"
                        wide: page.wide
                        text: t`Your agents, your machines, your shell.`
                    }

                    Text {
                        width: parent.width
                        text: t`Run the MC on Linux or macOS, connect the coding agents you already pay for, and start running them side by side.`
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.size: Theme.bodySize
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine
                        wrap: Text.WordWrap
                    }
                }

                Flow {
                    width: parent.width
                    spacing: Theme.s

                    LinkButton {
                        primary: true
                        label: t`Download`
                        accessibleName: t`Go to the download page`
                        href: "/download/"
                    }
                    LinkButton {
                        label: t`View on GitHub`
                        href: Content.github
                    }
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`HAL-C2 is early and open source. Expect rough edges — issues, ideas, and pull requests are welcome.`
                    color: Theme.textMuted
                    font.family: Theme.mono
                    font.size: Theme.captionSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.captionLine
                    wrap: Text.WordWrap
                }
            }
        }
    }
}
