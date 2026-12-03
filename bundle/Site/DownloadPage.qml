import QtQuick
import Site
import Ljos.Core
import "excerpts.js" as Excerpts

// /download/: an accurate, friendly guide to what exists today—single-file
// MC binaries on GitHub Releases, signing in your providers, building a
// client from source, T3 Code migration, and project credit.
PageBase {
    id: page

    readonly property int gap: wide ? Theme.columnGap : Theme.compactColumnGap
    readonly property int threeCols: width >= 820 ? 3 : 1
    readonly property int thirdWidth: threeCols === 3 ? Math.floor((width - 2 * gap) / 3) : width

    // -----------------------------------------------------------------
    // Hero + Step 1: The MC server (above the fold)
    // -----------------------------------------------------------------
    Column {
        width: parent.width
        spacing: page.wide ? Theme.xxl : Theme.xl

        // Hero
        Column {
            width: parent.width
            spacing: Theme.m

            Row {
                spacing: Theme.s
                Text {
                    text: t`DOWNLOAD`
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
                width: Math.min(parent.width, 760)
                level: "hero"
                headingLevel: 1
                wide: page.wide
                text: t`Get HAL-C2`
            }

            Text {
                width: Math.min(parent.width, Theme.measure)
                text: t`HAL-C2 is early and open source. Expect rough edges—the MC server ships as a single binary today, and the desktop, terminal, and phone clients build from source.`
                color: Theme.textMuted
                font.family: Theme.sans
                font.pixelSize: page.wide ? Theme.subtitleSize : Theme.bodySize
                lineHeightMode: Text.FixedHeight
                lineHeight: page.wide ? Theme.subtitleLine : Theme.bodyLine
                wrapMode: Text.Wrap
            }

            Flow {
                width: parent.width
                spacing: Theme.s

                LinkButton {
                    primary: true
                    label: t`MC releases on GitHub`
                    href: Content.releases
                }
                LinkButton {
                    label: t`Source on GitHub`
                    href: Content.github
                }
            }
        }

        // Step 1: The MC (mission control server)
        Column {
            width: parent.width
            spacing: page.wide ? Theme.xl : Theme.l

            Column {
                width: parent.width
                spacing: Theme.s

                Row {
                    spacing: Theme.s
                    Text {
                        text: t`STEP 01`
                        color: Theme.accent
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.1
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: 28
                        height: 1
                        color: Theme.accent
                        opacity: 0.55
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Heading {
                    width: Math.min(parent.width, 760)
                    level: "display"
                    headingLevel: 2
                    wide: page.wide
                    text: t`Start with the MC`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    textFormat: Text.RichText
                    text: t`The MC (mission control) is the Elixir/OTP server that drives your agents and keeps threads in a local SQLite event log. Releases tagged <code>mc-v&lt;version&gt;</code> ship a self-contained binary alongside its <code>.sha256</code> checksum—no Erlang or Elixir needed.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            // Three platform binary cards
            Grid {
                id: platformGrid
                width: parent.width
                columns: page.threeCols
                columnSpacing: page.gap
                rowSpacing: page.gap

                readonly property int tallest: Math.max(macCard.contentHeight, linuxX64Card.contentHeight, linuxArmCard.contentHeight)

                DownloadPlatformCard {
                    id: macCard
                    width: page.thirdWidth
                    height: page.threeCols === 3 ? platformGrid.tallest : contentHeight
                    platform: t`macOS · Apple Silicon`
                    arch: "darwin-arm64"
                    filename: "hal-c2-mc-<version>-darwin-arm64"
                    serviceNote: t`Release tag mc-v<version> with .sha256 · installs as a launchd agent.`
                    featured: true
                }

                DownloadPlatformCard {
                    id: linuxX64Card
                    width: page.thirdWidth
                    height: page.threeCols === 3 ? platformGrid.tallest : contentHeight
                    platform: t`Linux · x86_64`
                    arch: "linux-x64"
                    filename: "hal-c2-mc-<version>-linux-x64"
                    serviceNote: t`Release tag mc-v<version> with .sha256 · installs as a systemd user unit.`
                }

                DownloadPlatformCard {
                    id: linuxArmCard
                    width: page.thirdWidth
                    height: page.threeCols === 3 ? platformGrid.tallest : contentHeight
                    platform: t`Linux · ARM64`
                    arch: "linux-arm64"
                    filename: "hal-c2-mc-<version>-linux-arm64"
                    serviceNote: t`Release tag mc-v<version> with .sha256 · installs as a systemd user unit.`
                }
            }

            // Shell commands for running, installing, and pairing the MC
            Column {
                width: parent.width
                spacing: Theme.s

                CodeBlock {
                    width: parent.width
                    label: t`shell · run, install, pair`
                    html: Excerpts.downloadMc.html
                    code: Excerpts.downloadMc.code
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Clients pair with the MC through that one-time link—locally, over your LAN, or over Tailscale.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.captionSize + 1
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.captionLine + 2
                    wrapMode: Text.Wrap
                }
            }
        }
    }

    // -----------------------------------------------------------------
    // Step 2: Sign in your providers
    // -----------------------------------------------------------------
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: page.wide ? Theme.xl : Theme.l

            Column {
                width: parent.width
                spacing: Theme.s

                Row {
                    spacing: Theme.s
                    Text {
                        text: t`STEP 02`
                        color: Theme.accent2Text
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.1
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: 28
                        height: 1
                        color: Theme.accent2
                        opacity: 0.65
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Heading {
                    width: Math.min(parent.width, 760)
                    level: "display"
                    headingLevel: 2
                    wide: page.wide
                    text: t`Sign in your providers`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Install and sign in each provider CLI on the machine that runs the MC—that stays true even when you control it from a phone or another laptop.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            Panel {
                id: authPanel
                width: parent.width
                padding: page.wide ? Theme.xl : Theme.l
                raised: true

                Column {
                    width: authPanel.innerWidth
                    spacing: Theme.l

                    Grid {
                        id: authGrid
                        width: parent.width
                        columns: page.width >= 760 ? 2 : 1
                        columnSpacing: Theme.xl
                        rowSpacing: Theme.m

                        readonly property int cellW: columns === 2 ? Math.floor((width - Theme.xl) / 2) : width

                        Repeater {
                            model: [
                                { name: t`Claude Code`, cmd: "claude auth login" },
                                { name: t`Codex`, cmd: "codex login" },
                                { name: t`Cursor`, cmd: "agent login" },
                                { name: t`Grok Build`, cmd: "grok login" },
                                { name: t`OpenCode`, cmd: "opencode auth login" },
                                { name: t`Antigravity & ACP Registry`, cmd: t`Settings → Providers` }
                            ]

                            delegate: Column {
                                required property var modelData
                                width: authGrid.cellW
                                spacing: 4

                                Text {
                                    width: parent.width
                                    text: modelData.name
                                    color: Theme.onCanvasStrong
                                    font.family: Theme.sans
                                    font.pixelSize: Theme.bodySize - 1
                                    font.weight: Font.DemiBold
                                    wrapMode: Text.Wrap
                                }
                                Rectangle {
                                    width: parent.width
                                    height: cmdText.implicitHeight + 12
                                    radius: Theme.radiusSmall
                                    color: Theme.codeBg
                                    border.width: 1
                                    border.color: Theme.divider

                                    Text {
                                        id: cmdText
                                        x: 10
                                        y: 6
                                        width: parent.width - 20
                                        text: modelData.cmd
                                        color: Theme.codeFg
                                        font.family: Theme.mono
                                        font.pixelSize: Theme.codeSize - 1
                                        lineHeightMode: Text.FixedHeight
                                        lineHeight: 20
                                        wrapMode: Text.Wrap
                                    }
                                }
                            }
                        }
                    }

                    LinkButton {
                        quiet: true
                        label: t`See all supported providers`
                        href: "/providers/"
                    }
                }
            }
        }
    }

    // -----------------------------------------------------------------
    // Step 3: Pick a client (built from source today)
    // -----------------------------------------------------------------
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: page.wide ? Theme.xl : Theme.l

            Column {
                width: parent.width
                spacing: Theme.s

                Row {
                    spacing: Theme.s
                    Text {
                        text: t`STEP 03`
                        color: Theme.accent3
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.1
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Rectangle {
                        width: 28
                        height: 1
                        color: Theme.accent3
                        opacity: 0.55
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Heading {
                    width: Math.min(parent.width, 760)
                    level: "display"
                    headingLevel: 2
                    wide: page.wide
                    text: t`Run a client`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`There is no packaged desktop, terminal, or phone installer yet. Clone the repository and build from source with mise—it pins Erlang, Elixir, Node, and Bun for you.`
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            // Build from source commands
            CodeBlock {
                width: parent.width
                label: t`shell · build from source`
                html: Excerpts.downloadSource.html
                code: Excerpts.downloadSource.code
            }

            // Three client cards
            Grid {
                id: clientGrid
                width: parent.width
                columns: page.threeCols
                columnSpacing: page.gap
                rowSpacing: page.gap

                readonly property int cardH: Math.max(deskCard.implicitHeight, tuiCard.implicitHeight, phoneCard.implicitHeight)

                Panel {
                    id: deskCard
                    width: page.thirdWidth
                    height: page.threeCols === 3 ? clientGrid.cardH : implicitHeight
                    padding: Theme.l
                    raised: true

                    Column {
                        width: deskCard.innerWidth
                        spacing: Theme.s

                        Text {
                            text: t`LINUX · MACOS`
                            color: Theme.accent
                            font.family: Theme.mono
                            font.pixelSize: Theme.captionSize
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.0
                        }
                        Heading {
                            width: parent.width
                            level: "title"
                            headingLevel: 3
                            wide: page.wide
                            text: t`Desktop app`
                        }
                        Text {
                            width: parent.width
                            textFormat: Text.RichText
                            text: t`Built on the Ljós Rust QML runtime. Run <code>mise run mc</code> and <code>mise run desktop</code> from a checkout, or <code>mise run release:install</code> to install both for your user. No packaged installer yet.`
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.pixelSize: Theme.bodySize - 1
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.bodyLine - 2
                            wrapMode: Text.Wrap
                        }
                    }
                }

                Panel {
                    id: tuiCard
                    width: page.thirdWidth
                    height: page.threeCols === 3 ? clientGrid.cardH : implicitHeight
                    padding: Theme.l
                    raised: true

                    Column {
                        width: tuiCard.innerWidth
                        spacing: Theme.s

                        Text {
                            text: t`TERMINAL · SSH`
                            color: Theme.accent2Text
                            font.family: Theme.mono
                            font.pixelSize: Theme.captionSize
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.0
                        }
                        Heading {
                            width: parent.width
                            level: "title"
                            headingLevel: 3
                            wide: page.wide
                            text: t`Terminal client (TUI)`
                        }
                        Text {
                            width: parent.width
                            textFormat: Text.RichText
                            text: t`QML rendered in your terminal with OpenTUI. Built from source and launched with <code>mise run tui</code> against a local or remote MC.`
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.pixelSize: Theme.bodySize - 1
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.bodyLine - 2
                            wrapMode: Text.Wrap
                        }
                    }
                }

                Panel {
                    id: phoneCard
                    width: page.thirdWidth
                    height: page.threeCols === 3 ? clientGrid.cardH : implicitHeight
                    padding: Theme.l
                    raised: true

                    Column {
                        width: phoneCard.innerWidth
                        spacing: Theme.s

                        Text {
                            text: t`ANDROID FIRST`
                            color: Theme.accent3
                            font.family: Theme.mono
                            font.pixelSize: Theme.captionSize
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1.0
                        }
                        Heading {
                            width: parent.width
                            level: "title"
                            headingLevel: 3
                            wide: page.wide
                            text: t`Phone client`
                        }
                        Text {
                            width: parent.width
                            textFormat: Text.RichText
                            text: t`The desktop’s QML adapted for a phone layout, built from source. Compile and install to an attached device with <code>mise run mobile:android</code>.`
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.pixelSize: Theme.bodySize - 1
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.bodyLine - 2
                            wrapMode: Text.Wrap
                        }
                    }
                }
            }

            // Small, unobtrusive "Not yet" note
            Panel {
                id: notYetPanel
                width: parent.width
                padding: Theme.m
                raised: false

                Flow {
                    width: notYetPanel.innerWidth
                    spacing: Theme.s

                    Text {
                        text: t`NOT YET`
                        color: Theme.textMuted
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.0
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine - 2
                    }

                    Text {
                        width: Math.min(notYetPanel.innerWidth, implicitWidth)
                        text: t`Windows and Intel Mac builds are not available yet.`
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.pixelSize: Theme.bodySize - 1
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine - 2
                        wrapMode: Text.Wrap
                    }
                }
            }
        }
    }

    // -----------------------------------------------------------------
    // Coming from T3 Code? + Credit & GitHub
    // -----------------------------------------------------------------
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: page.wide ? Theme.xl : Theme.l

            Panel {
                id: t3Panel
                width: parent.width
                padding: page.wide ? Theme.xl : Theme.l
                raised: true

                Column {
                    width: t3Panel.innerWidth
                    spacing: Theme.s

                    Text {
                        text: t`MIGRATION`
                        color: Theme.accent2Text
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.1
                    }

                    Heading {
                        width: Math.min(parent.width, 700)
                        level: "headline"
                        headingLevel: 2
                        wide: page.wide
                        text: t`Coming from T3 Code?`
                    }

                    Text {
                        width: Math.min(parent.width, Theme.measure)
                        textFormat: Text.RichText
                        text: t`On its first run, HAL-C2 imports your projects, threads, and settings from <code>~/.t3</code>. Your existing T3 Code directory is only read, never modified, so T3 Code keeps working alongside it.`
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.pixelSize: Theme.bodySize
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine
                        wrapMode: Text.Wrap
                    }
                }
            }

            // Credit line + GitHub CTA
            Panel {
                id: creditPanel
                width: parent.width
                padding: page.wide ? Theme.xl : Theme.l
                raised: true

                Column {
                    width: creditPanel.innerWidth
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

                    Text {
                        width: Math.min(parent.width, Theme.measure)
                        text: t`HAL-C2 is a fork of T3 Code, standing on the work of its contributors.`
                        color: Theme.onCanvasStrong
                        font.family: Theme.display
                        font.pixelSize: page.wide ? 22 : 19
                        font.weight: Font.DemiBold
                        lineHeightMode: Text.FixedHeight
                        lineHeight: page.wide ? 30 : 26
                        wrapMode: Text.Wrap
                    }

                    Text {
                        width: Math.min(parent.width, Theme.measure)
                        text: t`Browse the repository, inspect the MC releases, or see how HAL-C2 works across multiple providers.`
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
                            label: t`HAL-C2 on GitHub`
                            href: Content.github
                        }
                        LinkButton {
                            label: t`GitHub Releases`
                            href: Content.releases
                        }
                        LinkButton {
                            quiet: true
                            label: t`Explore providers`
                            href: "/providers/"
                        }
                    }
                }
            }
        }
    }
}
