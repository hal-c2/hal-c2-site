import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "../nav.js" as Nav
import "kinds.ts" as K

// The front page (`/`): the hero, and under it HAL-C2 itself (its own
// QML in a window, ShellPreview), the provider strip, four pillars, six
// everyday essentials, and a calm closing CTA.
PageBase {
    id: page

    readonly property list<K.Logo> providers: [
        { name: t`Claude Code`, icon: "/harnesses/claude-ai-icon.svg", w: 18, h: 18 },
        { name: t`Codex`, icon: "/harnesses/openai_dark.svg", w: 18, h: 18 },
        { name: t`Cursor`, icon: "/harnesses/cursor_light.svg", w: 16, h: 18 },
        { name: t`Grok Build`, icon: "/harnesses/grok-dark.svg", w: 18, h: 18 },
        { name: t`OpenCode`, icon: "/harnesses/opencode-dark.svg", w: 18, h: 18 },
        { name: t`Antigravity`, icon: "/harnesses/antigravity.png", w: 18, h: 18 }
    ]

    // -----------------------------------------------------------------
    // 1. Hero — the words, and under them HAL-C2 itself at the page's
    //    width, in a window: its own QML, on stand-in data.
    Column {
        id: hero
        width: page.width
        spacing: page.wide ? Theme.xxl : Theme.xl

        Column {
            id: heroWords
            width: Math.min(page.width, Theme.measure + 120)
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
                    label: t`Rewrite the shell`
                    href: "/shells/"
                }
            }
        }

        Column {
            width: page.width
            spacing: Theme.s

            ShellPreview {
                width: parent.width
                windowHeight: page.wide ? 680 : 560
            }

            Text {
                width: parent.width
                text: t`HAL-C2's own QML, running in your browser on stand-in data: pick a shell to swap in one of the example shell.qml files HAL-C2 ships.`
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
    // 4. Everyday essentials — compact six-item grid.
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
    // 5. Closing CTA — Download + GitHub + honest early-stage note.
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
