import QtQuick
import Site
import Ljos.Core

// /providers/: every coding agent you already subscribe to, controlled from
// one surface—how each connects, four ways to combine them, and where
// HAL-C2 stays honest about differences between harnesses.
PageBase {
    id: page

    readonly property int gap: wide ? Theme.columnGap : Theme.compactColumnGap
    readonly property int gridCols: width >= 900 ? 3 : width >= 580 ? 2 : 1
    readonly property int cardWidth: gridCols > 1 ? Math.floor((width - (gridCols - 1) * gap) / gridCols) : width

    // -----------------------------------------------------------------
    // Hero + Provider Grid (above the fold)
    // -----------------------------------------------------------------
    Column {
        width: parent.width
        spacing: page.wide ? Theme.xxl : Theme.xl

        // Hero header
        Column {
            width: parent.width
            spacing: Theme.m

            Row {
                spacing: Theme.s
                Text {
                    text: t`PROVIDERS`
                    color: Theme.accent
                    font.family: Theme.mono
                    font.pixelSize: Theme.captionSize
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.2
                    anchors.verticalCenter: parent.verticalCenter
                }
                Rectangle {
                    width: 48
                    height: 1
                    anchors.verticalCenter: parent.verticalCenter
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.accent }
                        GradientStop { position: 0.6; color: Theme.accent3 }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }
            }

            Heading {
                width: Math.min(parent.width, 820)
                level: "hero"
                headingLevel: 1
                wide: page.wide
                text: t`Every agent you pay for, in one place.`
            }

            Text {
                width: Math.min(parent.width, Theme.measure)
                text: t`HAL-C2 drives the coding agents already signed in on your machine—Claude Code, Codex, Cursor, Grok Build, OpenCode, Google Antigravity, Pi, Muse Code, and any ACP Registry agent—with the subscriptions you already have.`
                color: Theme.textMuted
                font.family: Theme.sans
                font.pixelSize: page.wide ? Theme.subtitleSize : Theme.bodySize
                lineHeightMode: Text.FixedHeight
                lineHeight: page.wide ? Theme.subtitleLine : Theme.bodyLine
                wrapMode: Text.Wrap
            }
        }

        // Provider grid: 9 cards (3x3 desktop, 2-col tablet, 1-col phone).
        Grid {
            id: providerGrid
            width: parent.width
            columns: page.gridCols
            columnSpacing: page.gap
            rowSpacing: page.gap

            readonly property int row1H: Math.max(pClaude.contentHeight, pCodex.contentHeight, pCursor.contentHeight)
            readonly property int row2H: Math.max(pGrok.contentHeight, pOpenCode.contentHeight, pAntigravity.contentHeight)
            readonly property int row3H: Math.max(pPi.contentHeight, pMuse.contentHeight, pAcp.contentHeight)
            readonly property int allH: Math.max(row1H, row2H, row3H)

            ProvidersCard {
                id: pClaude
                width: page.cardWidth
                height: page.gridCols === 3 ? providerGrid.row1H : page.gridCols === 2 ? providerGrid.allH : contentHeight
                name: t`Claude Code`
                logo: "/harnesses/claude-ai-icon.svg"
                logoTone: "dark"
                meta: t`CLI · Usage limits`
                how: t`Drives your local Claude Code CLI once authenticated with <code>claude auth login</code>.`
            }

            ProvidersCard {
                id: pCodex
                width: page.cardWidth
                height: page.gridCols === 3 ? providerGrid.row1H : page.gridCols === 2 ? providerGrid.allH : contentHeight
                name: t`Codex`
                logo: "/harnesses/openai_dark.svg"
                logoTone: "dark"
                meta: t`CLI · Usage limits`
                how: t`Connects to OpenAI’s local Codex CLI after you sign in with <code>codex login</code>.`
            }

            ProvidersCard {
                id: pCursor
                width: page.cardWidth
                height: page.gridCols === 3 ? providerGrid.row1H : page.gridCols === 2 ? providerGrid.allH : contentHeight
                name: t`Cursor`
                logo: "/harnesses/cursor_light.svg"
                logoTone: "dark"
                meta: t`@cursor/sdk · CLI`
                how: t`Runs Cursor’s agent through <code>@cursor/sdk</code> and <code>agent login</code> on your machine.`
            }

            ProvidersCard {
                id: pGrok
                width: page.cardWidth
                height: page.gridCols === 3 ? providerGrid.row2H : page.gridCols === 2 ? providerGrid.allH : contentHeight
                name: t`Grok Build`
                logo: "/harnesses/grok-dark.svg"
                logoTone: "dark"
                meta: t`CLI · Usage limits`
                how: t`Drives xAI’s local Grok Build CLI after signing in with <code>grok login</code>.`
            }

            ProvidersCard {
                id: pOpenCode
                width: page.cardWidth
                height: page.gridCols === 3 ? providerGrid.row2H : page.gridCols === 2 ? providerGrid.allH : contentHeight
                name: t`OpenCode`
                logo: "/harnesses/opencode-dark.svg"
                logoTone: "dark"
                meta: t`CLI`
                how: t`Connects to your local OpenCode CLI authenticated via <code>opencode auth login</code>.`
            }

            ProvidersCard {
                id: pAntigravity
                width: page.cardWidth
                height: page.gridCols === 3 ? providerGrid.row2H : page.gridCols === 2 ? providerGrid.allH : contentHeight
                name: t`Google Antigravity`
                logo: "/harnesses/antigravity.png"
                logoTone: "light"
                meta: t`ACP Registry`
                how: t`Connects through its official ACP Registry entry and Google sign-in in HAL-C2 settings.`
            }

            ProvidersCard {
                id: pPi
                width: page.cardWidth
                height: page.gridCols === 3 ? providerGrid.row3H : page.gridCols === 2 ? providerGrid.allH : contentHeight
                name: t`Pi`
                monogram: "Pi"
                tone: "accent2"
                meta: t`CLI · ACP`
                how: t`Runs your local Pi CLI once you finish its login or API-key setup.`
            }

            ProvidersCard {
                id: pMuse
                width: page.cardWidth
                height: page.gridCols === 3 ? providerGrid.row3H : page.gridCols === 2 ? providerGrid.allH : contentHeight
                name: t`Muse Code`
                badge: t`beta`
                monogram: "Mu"
                tone: "accent3"
                meta: t`CLI`
                how: t`Early beta integration driving your local Muse Code CLI after <code>muse login</code>.`
            }

            ProvidersCard {
                id: pAcp
                width: page.cardWidth
                height: page.gridCols === 3 ? providerGrid.row3H : page.gridCols === 2 ? providerGrid.allH : contentHeight
                name: t`ACP Registry agents`
                monogram: "ACP"
                tone: "accent"
                meta: t`ACP v2 / v1`
                how: t`Search and add any agent in the official ACP Registry—such as Kimi Code—from provider settings.`
            }
        }
    }

    // -----------------------------------------------------------------
    // Heart of the page: Four ways to use more than one
    // -----------------------------------------------------------------
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: page.wide ? Theme.xl : Theme.l

            Column {
                width: parent.width
                spacing: Theme.s

                Text {
                    text: t`MULTI-PROVIDER WORKFLOWS`
                    color: Theme.accent
                    font.family: Theme.mono
                    font.pixelSize: Theme.captionSize
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.2
                }

                Heading {
                    width: Math.min(parent.width, 760)
                    level: "display"
                    headingLevel: 2
                    wide: page.wide
                    text: t`Four ways to use more than one`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`You do not have to pick one vendor for an entire repository—or even for a single thread.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            ProvidersWorkflows {
                width: parent.width
                wide: page.wide
            }
        }
    }

    // -----------------------------------------------------------------
    // Honest about differences
    // -----------------------------------------------------------------
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: page.wide ? Theme.xl : Theme.l

            Column {
                width: parent.width
                spacing: Theme.s

                Text {
                    text: t`TRANSPARENCY`
                    color: Theme.accent2Text
                    font.family: Theme.mono
                    font.pixelSize: Theme.captionSize
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.2
                }

                Heading {
                    width: Math.min(parent.width, 760)
                    level: "display"
                    headingLevel: 2
                    wide: page.wide
                    text: t`Honest about differences`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Every agent harness exposes different controls. HAL-C2 adapts to what each provider actually supports rather than hiding gaps behind guesswork.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            Grid {
                id: honestGrid
                width: parent.width
                columns: page.width >= 760 ? 2 : 1
                columnSpacing: page.gap
                rowSpacing: page.gap

                readonly property int colW: columns === 2 ? Math.floor((width - page.gap) / 2) : width
                readonly property int cardH: Math.max(capCard.implicitHeight, meterCard.implicitHeight)

                Panel {
                    id: capCard
                    width: honestGrid.colW
                    height: honestGrid.columns === 2 ? honestGrid.cardH : implicitHeight
                    padding: page.wide ? Theme.xl : Theme.l
                    raised: true

                    Column {
                        width: capCard.innerWidth
                        spacing: Theme.s

                        Text {
                            text: t`CAPABILITIES`
                            color: Theme.accent
                            font.family: Theme.mono
                            font.pixelSize: Theme.captionSize
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.1
                        }
                        Heading {
                            width: parent.width
                            level: "title"
                            headingLevel: 3
                            wide: page.wide
                            text: t`Capability-driven, not provider-name-driven`
                        }
                        Text {
                            width: parent.width
                            text: t`Behaviour in HAL-C2 follows what a harness declares it can do, never hardcoded guesses by brand name. When a provider cannot roll back a turn or support an action, HAL-C2 tells you plainly instead of faking it.`
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.pixelSize: Theme.bodySize
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.bodyLine
                            wrapMode: Text.Wrap
                        }
                    }
                }

                Panel {
                    id: meterCard
                    width: honestGrid.colW
                    height: honestGrid.columns === 2 ? honestGrid.cardH : implicitHeight
                    padding: page.wide ? Theme.xl : Theme.l
                    raised: true

                    Column {
                        width: meterCard.innerWidth
                        spacing: Theme.m

                        Column {
                            width: parent.width
                            spacing: Theme.s

                            Text {
                                text: t`USAGE LIMITS`
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize
                                font.weight: Font.DemiBold
                                font.letterSpacing: 1.1
                            }
                            Heading {
                                width: parent.width
                                level: "title"
                                headingLevel: 3
                                wide: page.wide
                                text: t`Usage-limit meters where providers report them`
                            }
                            Text {
                                width: parent.width
                                text: t`Track session usage and rate limits across connected accounts and machines. Built-in usage-limit meters cover Claude Code, Codex, and Grok Build.`
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.pixelSize: Theme.bodySize
                                lineHeightMode: Text.FixedHeight
                                lineHeight: Theme.bodyLine
                                wrapMode: Text.Wrap
                            }
                        }

                        // Calm non-numeric schematic bar strip for the 3 metered providers.
                        Rectangle {
                            width: parent.width
                            height: metersCol.implicitHeight + 2 * Theme.s
                            radius: Theme.radiusSmall
                            color: Theme.stage
                            border.width: 1
                            border.color: Theme.stageEdge

                            Column {
                                id: metersCol
                                x: Theme.s
                                y: Theme.s
                                width: parent.width - 2 * Theme.s
                                spacing: Theme.xs

                                Row {
                                    width: parent.width
                                    spacing: Theme.s
                                    Text {
                                        width: 96
                                        text: t`Claude Code`
                                        color: Theme.text
                                        font.family: Theme.mono
                                        font.pixelSize: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Rectangle {
                                        width: Math.max(40, parent.width - 96 - Theme.s)
                                        height: 6
                                        radius: 3
                                        color: Theme.divider
                                        anchors.verticalCenter: parent.verticalCenter
                                        Rectangle {
                                            width: Math.round(parent.width * 0.64)
                                            height: parent.height
                                            radius: 3
                                            color: Theme.accent
                                        }
                                    }
                                }

                                Row {
                                    width: parent.width
                                    spacing: Theme.s
                                    Text {
                                        width: 96
                                        text: t`Codex`
                                        color: Theme.text
                                        font.family: Theme.mono
                                        font.pixelSize: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Rectangle {
                                        width: Math.max(40, parent.width - 96 - Theme.s)
                                        height: 6
                                        radius: 3
                                        color: Theme.divider
                                        anchors.verticalCenter: parent.verticalCenter
                                        Rectangle {
                                            width: Math.round(parent.width * 0.42)
                                            height: parent.height
                                            radius: 3
                                            color: Theme.accent2
                                        }
                                    }
                                }

                                Row {
                                    width: parent.width
                                    spacing: Theme.s
                                    Text {
                                        width: 96
                                        text: t`Grok Build`
                                        color: Theme.text
                                        font.family: Theme.mono
                                        font.pixelSize: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                    }
                                    Rectangle {
                                        width: Math.max(40, parent.width - 96 - Theme.s)
                                        height: 6
                                        radius: 3
                                        color: Theme.divider
                                        anchors.verticalCenter: parent.verticalCenter
                                        Rectangle {
                                            width: Math.round(parent.width * 0.28)
                                            height: parent.height
                                            radius: 3
                                            color: Theme.accent3
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // -----------------------------------------------------------------
    // Closing CTA
    // -----------------------------------------------------------------
    Rise {
        width: page.width

        Panel {
            id: ctaPanel
            width: parent.width
            padding: page.wide ? Theme.xl : Theme.l
            raised: true

            Column {
                width: ctaPanel.innerWidth
                spacing: Theme.m

                Rectangle {
                    width: Math.min(240, parent.width)
                    height: 2
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: Theme.accent }
                        GradientStop { position: 0.6; color: Theme.accent3 }
                        GradientStop { position: 1.0; color: "transparent" }
                    }
                }

                Heading {
                    width: Math.min(parent.width, 700)
                    level: "headline"
                    headingLevel: 2
                    wide: page.wide
                    text: t`Ready to run your agents together?`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Download the MC server for your machine, or see how HAL-C2 connects providers with flows and plugins.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }

                Flow {
                    width: parent.width
                    spacing: Theme.s

                    LinkButton {
                        primary: true
                        label: t`Get HAL-C2`
                        href: "/download/"
                    }
                    LinkButton {
                        label: t`Explore flows`
                        href: "/flows/"
                    }
                    LinkButton {
                        quiet: true
                        label: t`See plugins`
                        href: "/plugins/"
                    }
                }
            }
        }
    }
}
