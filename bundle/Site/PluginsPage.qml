import QtQuick
import Site
import Ljos.Core
import "excerpts.js" as Excerpts
import "../nav.js" as Nav

// /plugins/ — "Plugins all the way down"
PageBase {
    id: page

    readonly property int twoColGap: wide ? Theme.l : Theme.m
    readonly property real halfWidth: wide ? Math.floor((page.width - twoColGap) / 2) : page.width
    readonly property real thirdWidth: wide ? Math.floor((page.width - 2 * Theme.m) / 3) : page.width

    readonly property var uiSlots: ["sidebar.footer", "composer.actions", "statusbar", "pages"]
    readonly property var mcFolders: ["plugin.json", "mc/ (Elixir)", "ui/ (QML)", "assets/"]

    readonly property var capabilities: [
        {
            mark: "01",
            title: t`Pages`,
            body: t`Add new tabs right beside Threads at the top of the window, reaching every app connected to that machine.`,
            href: ""
        },
        {
            mark: "02",
            title: t`Threads`,
            body: t`Start agent threads that carry the plugin's own mark in the thread list and a custom header above the conversation.`,
            href: ""
        },
        {
            mark: "03",
            title: t`Provider instances`,
            body: t`Add managed entries to Settings › Providers — for example, routing Claude and Codex through a local proxy.`,
            href: ""
        },
        {
            mark: "04",
            title: t`Settings pages`,
            body: t`Register a configuration panel inside Settings › Plugins with server-side validation and restart controls.`,
            href: ""
        },
        {
            mark: "05",
            title: t`Tools for agents`,
            body: t`Expose new tools to every coding agent through HAL-C2's built-in MCP server.`,
            href: ""
        },
        {
            mark: "06",
            title: t`Flow node types`,
            body: t`Register custom triggers, reads, transforms, and effects in the visual node editor.`,
            href: "/flows/"
        },
        {
            mark: "07",
            title: t`Shipped flows`,
            body: t`Bundle ready-to-run graphs alongside your plugin so users can enable automation in one click.`,
            href: "/flows/"
        }
    ]

    readonly property var pluginKinds: [
        "providerAdapter", "mcpToolPack", "gitHost",
        "notificationChannel", "textGeneration", "extension"
    ]

    readonly property var trustPoints: [
        {
            mark: "01",
            title: t`Explicit permissions, with reasons`,
            body: t`Every MC plugin declares what it asks for — such as pullRequests:write, threads:create, turns:observe, agentTools, or textGeneration — alongside a plain reason, granted one by one.`
        },
        {
            mark: "02",
            title: t`Updates pause if they ask for more`,
            body: t`Plugins you install start turned off. If a later update requests a new permission you have not granted, HAL-C2 waits until you review and approve it.`
        },
        {
            mark: "03",
            title: t`Clear warning on URL plugins`,
            body: t`Pasting a URL into Settings › Plugins always asks before downloading and reminds you that URL plugins are unsigned and run with the app's access.`
        },
        {
            mark: "04",
            title: t`Check that it compiles first`,
            body: t`Test whether an MC plugin's Elixir code compiles cleanly in Settings › Plugins before enabling it or granting any permissions.`
        }
    ]

    readonly property var bundledPlugins: [
        {
            name: t`Code Review`,
            uses: t`pull requests · agent tools`,
            about: t`An agent reviews pull requests on your chosen repositories, and you decide what reaches GitHub.`
        },
        {
            name: t`Planner`,
            uses: t`boards · milestones · Slack`,
            about: t`Plan tasks and milestones as a Gantt chart, board, or list, with agents proposing changes.`
        },
        {
            name: t`Issue Tracker`,
            uses: t`issues · threads`,
            about: t`A triage queue over GitHub issues — agents prioritise, ask for follow-up, and summarise while you apply.`
        },
        {
            name: t`Maintenance`,
            uses: t`scheduled · pull requests`,
            about: t`Scheduled repository upkeep; you decide whether its branch becomes a pull request.`
        },
        {
            name: t`TokenEconomizer`,
            uses: t`turns · tool pruning`,
            about: t`Redirects an agent stuck in a loop and turns off tools a project never uses on the next conversation.`
        },
        {
            name: t`Office`,
            uses: t`threads · turns`,
            about: t`Your threads as people in a pixel-art office: who works, who waits, who talks to whom, and who is asking you.`
        },
        {
            name: t`Memory`,
            uses: t`agent tools · shared`,
            about: t`One shared memory across every agent, whatever its provider; outside content waits for your approval.`
        },
        {
            name: t`CLIProxyAPI`,
            uses: t`provider instances`,
            about: t`Route Claude and Codex through several subscriptions taking turns, or send your own API keys upstream.`
        }
    ]

    // =========================================================================
    // 1. HERO + TWO KINDS SIDE BY SIDE
    // =========================================================================
    Column {
        width: page.width
        spacing: page.wide ? Theme.xl : Theme.l

        Column {
            width: Math.min(page.width, Theme.measure + 120)
            spacing: Theme.m

            Row {
                spacing: Theme.xs
                Rectangle {
                    width: 24
                    height: 2
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.accent
                }
                Text {
                    text: t`PLUGINS`
                    textFormat: Text.PlainText
                    color: Theme.accent2Text
                    font.family: Theme.mono
                    font.pixelSize: Theme.captionSize
                    font.weight: Font.Medium
                }
            }

            Heading {
                width: parent.width
                level: "hero"
                wide: page.wide
                text: t`Plugins all the way down`
            }

            Text {
                width: Math.min(parent.width, Theme.measure)
                text: t`Extend HAL-C2 from a single-file status-bar widget up to server plugins that add pages, manage providers, and give every coding agent new tools.`
                textFormat: Text.PlainText
                color: Theme.textMuted
                font.family: Theme.sans
                font.pixelSize: page.wide ? Theme.subtitleSize : Theme.bodySize
                lineHeightMode: Text.FixedHeight
                lineHeight: page.wide ? Theme.subtitleLine : Theme.bodyLine
                wrapMode: Text.Wrap
            }
        }

        // Two kinds, side by side on desktop, stacked on phone.
        Flow {
            width: page.width
            spacing: page.twoColGap

            // Left: UI Plugins
            Panel {
                width: page.halfWidth
                padding: page.wide ? Theme.l : Theme.m
                raised: true

                Column {
                    width: parent.width
                    spacing: Theme.m

                    Row {
                        spacing: Theme.xs
                        Rectangle {
                            width: uiKindLbl.implicitWidth + 14
                            height: 22
                            radius: Theme.brackets ? 0 : Theme.radiusSmall
                            color: Theme.surfaceSelected
                            border.color: Theme.accent
                            border.width: 1
                            Text {
                                id: uiKindLbl
                                anchors.centerIn: parent
                                text: t`UI PLUGINS`
                                textFormat: Text.PlainText
                                color: Theme.accent
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize - 2
                                font.weight: Font.DemiBold
                            }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: t`Desktop + Terminal`
                            textFormat: Text.PlainText
                            color: Theme.textMuted
                            font.family: Theme.mono
                            font.pixelSize: Theme.captionSize - 1
                        }
                    }

                    Heading {
                        width: parent.width
                        level: "title"
                        headingLevel: 2
                        text: t`One QML file, hot-reloaded`
                    }

                    Text {
                        width: parent.width
                        text: t`Drop a QML file into your plugins folder — or load one from a URL. Saving reloads it live while a broken edit keeps the last working version running. Stick to Text, Row, Column, Rectangle, and Timer and the same file runs in the terminal client too.`
                        textFormat: Text.PlainText
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.pixelSize: Theme.bodySize - 1
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine - 2
                        wrapMode: Text.Wrap
                    }

                    Flow {
                        width: parent.width
                        spacing: Theme.xs
                        Repeater {
                            model: page.uiSlots
                            Rectangle {
                                required property string modelData
                                width: Math.min(slotTxt.implicitWidth + 14, parent.width)
                                height: 24
                                radius: Theme.brackets ? 0 : Theme.radiusSmall
                                color: Theme.surfaceRaised
                                border.color: Theme.divider
                                border.width: 1
                                Text {
                                    id: slotTxt
                                    anchors.centerIn: parent
                                    text: modelData
                                    textFormat: Text.PlainText
                                    color: Theme.text
                                    font.family: Theme.mono
                                    font.pixelSize: Theme.captionSize - 2
                                }
                            }
                        }
                    }

                    GalleryCode {
                        width: parent.width
                        compact: true
                        filePath: "clock.qml"
                        lang: "qml"
                        html: Excerpts.pluginClock.html
                        plainText: Excerpts.pluginClock.code
                    }
                }
            }

            // Right: MC Plugins
            Panel {
                width: page.halfWidth
                padding: page.wide ? Theme.l : Theme.m
                raised: true

                Column {
                    width: parent.width
                    spacing: Theme.m

                    Row {
                        spacing: Theme.xs
                        Rectangle {
                            width: mcKindLbl.implicitWidth + 14
                            height: 22
                            radius: Theme.brackets ? 0 : Theme.radiusSmall
                            color: Theme.surfaceRaised
                            border.color: Theme.accent2
                            border.width: 1
                            Text {
                                id: mcKindLbl
                                anchors.centerIn: parent
                                text: t`MC PLUGINS`
                                textFormat: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize - 2
                                font.weight: Font.DemiBold
                            }
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: t`Elixir + QML`
                            textFormat: Text.PlainText
                            color: Theme.textMuted
                            font.family: Theme.mono
                            font.pixelSize: Theme.captionSize - 1
                        }
                    }

                    Heading {
                        width: parent.width
                        level: "title"
                        headingLevel: 2
                        text: t`A package on your machine`
                    }

                    Text {
                        width: parent.width
                        text: t`An MC plugin is a folder on your Mission Control server with a plugin.json manifest, Elixir code in mc/, QML parts in ui/, and assets/. It runs on the machine and reaches every connected desktop, terminal, or phone.`
                        textFormat: Text.PlainText
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.pixelSize: Theme.bodySize - 1
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine - 2
                        wrapMode: Text.Wrap
                    }

                    Flow {
                        width: parent.width
                        spacing: Theme.xs
                        Repeater {
                            model: page.mcFolders
                            Rectangle {
                                required property string modelData
                                width: Math.min(dirTxt.implicitWidth + 14, parent.width)
                                height: 24
                                radius: Theme.brackets ? 0 : Theme.radiusSmall
                                color: Theme.surfaceRaised
                                border.color: Theme.divider
                                border.width: 1
                                Text {
                                    id: dirTxt
                                    anchors.centerIn: parent
                                    text: modelData
                                    textFormat: Text.PlainText
                                    color: Theme.text
                                    font.family: Theme.mono
                                    font.pixelSize: Theme.captionSize - 2
                                }
                            }
                        }
                    }

                    GalleryCode {
                        width: parent.width
                        compact: true
                        filePath: "plugins/code-review/plugin.json"
                        lang: "json"
                        html: Excerpts.pluginCodeReview.html
                        plainText: Excerpts.pluginCodeReview.code
                    }
                }
            }
        }
    }

    // =========================================================================
    // 2. SLOTS DIAGRAM
    // =========================================================================
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: Theme.l

            Column {
                width: Math.min(parent.width, Theme.measure + 60)
                spacing: Theme.xs

                Heading {
                    width: parent.width
                    level: "display"
                    wide: page.wide
                    headingLevel: 2
                    text: t`Snap into any slot`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`A UI plugin declares a Contribution naming the slot it targets — sidebar.footer, composer.actions, or statusbar — and HAL-C2 places it there automatically.`
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            PluginSlotsDiagram {
                width: parent.width
                wide: page.wide
            }
        }
    }

    // =========================================================================
    // 3. WHAT A PLUGIN CAN ADD
    // =========================================================================
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: Theme.l

            Column {
                width: Math.min(parent.width, Theme.measure + 60)
                spacing: Theme.xs

                Heading {
                    width: parent.width
                    level: "display"
                    wide: page.wide
                    headingLevel: 2
                    text: t`What a plugin can add`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Running plugins extend both the workspace you see and the tools your agents can call.`
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            Flow {
                width: parent.width
                spacing: Theme.m

                Repeater {
                    model: page.capabilities

                    FeatureCard {
                        required property var modelData
                        width: page.thirdWidth
                        mark: modelData.mark
                        title: modelData.title
                        body: modelData.body
                        href: modelData.href
                        onFollowed: (href) => Nav.go(Nav.at(Content.base, href))
                    }
                }
            }

            // Plugin kinds reference row.
            Panel {
                width: parent.width
                padding: Theme.m

                Column {
                    width: parent.width
                    spacing: Theme.xs

                    Text {
                        text: t`PLUGIN KINDS`
                        textFormat: Text.PlainText
                        color: Theme.accent2Text
                        font.family: Theme.mono
                        font.pixelSize: Theme.captionSize - 1
                        font.weight: Font.Medium
                    }

                    Flow {
                        width: parent.width
                        spacing: Theme.xs

                        Repeater {
                            model: page.pluginKinds
                            Rectangle {
                                required property string modelData
                                width: Math.min(kindTxt.implicitWidth + 16, parent.width)
                                height: 28
                                radius: Theme.brackets ? 0 : Theme.radiusSmall
                                color: Theme.surfaceRaised
                                border.color: Theme.divider
                                border.width: 1
                                Text {
                                    id: kindTxt
                                    anchors.centerIn: parent
                                    text: modelData
                                    textFormat: Text.PlainText
                                    color: Theme.text
                                    font.family: Theme.mono
                                    font.pixelSize: Theme.captionSize - 1
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // 4. YOU STAY IN CHARGE
    // =========================================================================
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: Theme.l

            Column {
                width: Math.min(parent.width, Theme.measure + 60)
                spacing: Theme.xs

                Heading {
                    width: parent.width
                    level: "display"
                    wide: page.wide
                    headingLevel: 2
                    text: t`You stay in charge`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Nothing runs behind your back. Permissions are explained up front, updates never silently expand access, and you can check code before turning it on.`
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            Flow {
                width: parent.width
                spacing: page.twoColGap

                Repeater {
                    model: page.trustPoints

                    Panel {
                        required property var modelData
                        width: page.halfWidth
                        padding: Theme.m
                        raised: true

                        Column {
                            width: parent.width
                            spacing: Theme.xs

                            Row {
                                spacing: Theme.xs
                                Rectangle {
                                    width: 3
                                    height: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.accent
                                }
                                Text {
                                    text: modelData.mark
                                    textFormat: Text.PlainText
                                    color: Theme.accent2Text
                                    font.family: Theme.mono
                                    font.pixelSize: Theme.captionSize
                                    font.weight: Font.Medium
                                }
                            }

                            Text {
                                width: parent.width
                                text: modelData.title
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.family: Theme.sans
                                font.pixelSize: Theme.subtitleSize
                                font.weight: Font.DemiBold
                                wrapMode: Text.Wrap
                            }

                            Text {
                                width: parent.width
                                text: modelData.body
                                textFormat: Text.PlainText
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
        }
    }

    // =========================================================================
    // 5. BUNDLED PLUGINS
    // =========================================================================
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: Theme.l

            Column {
                width: Math.min(parent.width, Theme.measure + 60)
                spacing: Theme.xs

                Heading {
                    width: parent.width
                    level: "display"
                    wide: page.wide
                    headingLevel: 2
                    text: t`Bundled with HAL-C2`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Eight MC plugins ship with every Mission Control. Switch any of them on or off, or place a folder with the same name in your plugins directory to override it.`
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            Flow {
                width: parent.width
                spacing: page.twoColGap

                Repeater {
                    model: page.bundledPlugins

                    Panel {
                        required property var modelData
                        width: page.halfWidth
                        padding: Theme.m

                        Column {
                            width: parent.width
                            spacing: Theme.xs

                            Item {
                                width: parent.width
                                height: Math.max(plugName.implicitHeight, plugUses.implicitHeight)

                                Text {
                                    id: plugName
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.max(0, parent.width - (page.wide ? plugUses.implicitWidth + Theme.s : 0))
                                    text: modelData.name
                                    textFormat: Text.PlainText
                                    color: Theme.text
                                    font.family: Theme.sans
                                    font.pixelSize: Theme.subtitleSize
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }

                                Text {
                                    id: plugUses
                                    visible: page.wide
                                    x: parent.width - width
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.uses
                                    textFormat: Text.PlainText
                                    color: Theme.accent2Text
                                    font.family: Theme.mono
                                    font.pixelSize: Theme.captionSize - 1
                                }
                            }

                            Text {
                                visible: !page.wide
                                width: parent.width
                                text: modelData.uses
                                textFormat: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize - 1
                                wrapMode: Text.Wrap
                            }

                            Text {
                                width: parent.width
                                text: modelData.about
                                textFormat: Text.PlainText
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

            // Next steps CTA row.
            Flow {
                width: parent.width
                spacing: Theme.s

                LinkButton {
                    label: t`See Flows`
                    href: "/flows/"
                    primary: true
                }

                LinkButton {
                    label: t`Explore Shells`
                    href: "/shells/"
                }
            }
        }
    }
}
