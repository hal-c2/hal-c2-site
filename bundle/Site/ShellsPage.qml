import Ljos.Ui
import Ljos.Core
import Ljos.Layout
import Site
import "excerpts.ts" as Excerpts
import "kinds.ts" as K

// /shells/ — "Your desktop, your shell"
PageBase {
    id: page

    // The shell in the window: an example's folder, or "" for DefaultShell.
    property string selectedExample: ""

    readonly property int twoColGap: wide ? Theme.l : Theme.m
    readonly property real halfWidth: wide ? Math.floor((page.width - twoColGap) / 2) : page.width
    readonly property real thirdWidth: wide ? Math.floor((page.width - 2 * Theme.m) / 3) : page.width

    // HAL-C2's DefaultShell and its example shells
    // (apps/desktop-ljos/examples/), each running in the window above. Not
    // glass-macos: ljos-web has no QtQuick.Controls.macOS (hal-c2/ljos-web#313).
    readonly property list<K.Example> examples: [
        {
            id: "",
            name: t`Default`,
            summary: t`DefaultShell, the window HAL-C2 opens with no shell.qml of your own: thread sidebar, the thread, composer and panels. An example can extend it and swap one slot, or start from a bare ShellWindow.`,
            themeLabel: t`Built in · active theme`,
            filePath: "",
            excerpt: K.noExample.excerpt
        },
        {
            id: "minimal",
            name: t`Minimal`,
            summary: t`The stock dark palette with the title bar moved to the bottom. Copy its theme.json when you want to start from HAL-C2's default colours.`,
            themeLabel: t`Stock dark · 10px`,
            filePath: "examples/minimal/shell.qml",
            excerpt: Excerpts.shellMinimal
        },
        {
            id: "terminal",
            name: t`Terminal`,
            summary: t`Tokyo Night with a top status line (wordmark, prompt mark, counts, and model), mono type, and sharp corners. Built for tiling desktops like Omarchy.`,
            themeLabel: t`Tokyo Night · 4px · mono`,
            filePath: "examples/terminal/shell.qml",
            excerpt: Excerpts.shellTerminal
        },
        {
            id: "glass",
            name: t`Glass`,
            summary: t`One rounded graphite window with a hairline edge, traffic lights, a translucent sidebar for the compositor to blur behind, and an opaque content column.`,
            themeLabel: t`Graphite glass · blur`,
            filePath: "examples/glass/shell.qml",
            excerpt: Excerpts.shellGlass
        },
        {
            id: "dashboard",
            name: t`Dashboard`,
            summary: t`Rosé light theme with an icon rail for project scope and settings, plus a widget drawer over the centre for today, calendar, workspace, and thread meters.`,
            themeLabel: t`Rosé dashboard · 18px`,
            filePath: "examples/dashboard/shell.qml",
            excerpt: Excerpts.shellDashboard
        },
        {
            id: "folders",
            name: t`Folders`,
            summary: t`Extends DefaultShell in under forty lines, swapping the navigation panel for a FolderExplorer so you can browse and drop local folders as projects.`,
            themeLabel: t`DefaultShell · active theme`,
            filePath: "examples/folders/shell.qml",
            excerpt: Excerpts.shellFolders
        }
    ]

    readonly property K.Example activeExample: {
        for (const example of examples) {
            if (example.id === selectedExample)
                return example;
        }
        return examples[0] ?? K.noExample;
    }

    readonly property list<string> bricksList: [
        "TitleBar", "Sidebar", "SettingsNav", "SettingsHost",
        "CentreHost", "Workspace", "GitActions", "Composer",
        "RightPanel", "TerminalDrawer", "ShellTabs", "PluginPages",
        "Notifications"
    ]

    readonly property list<string> controlsList: [
        "ShellCard", "ShellButton", "ShellComboBox", "ShellTextField",
        "ShellMenu", "ShellIcon", "WindowControls"
    ]

    readonly property list<K.Api> singletonsList: [
        { api: "Shell.state.<key>", about: t`Live state published by HAL-C2 (sidebar, composer, workspace, git).` },
        { api: "Shell.dispatch(action, payload)", about: t`Trigger shell actions such as toggling the sidebar or opening settings.` },
        { api: "Theme.palette.color(role, fallback)", about: t`Read any role from theme.json, alongside Theme.radius, Theme.fontUi, and Theme.fontMono.` },
        { api: "Runtime.reload()", about: t`Reload the active shell on demand; saving shell.qml triggers it automatically.` }
    ]

    readonly property list<K.Point> steps: [
        {
            mark: "01",
            title: t`Copy an example`,
            body: t`Drop shell.qml and theme.json from any example into ~/.config/hal-c2/shell/.`
        },
        {
            mark: "02",
            title: t`Make it yours`,
            body: t`Move bricks, add your own QML widgets, or pull your terminal's palette with vp run theme:qt.`
        },
        {
            mark: "03",
            title: t`Save and watch it reload`,
            body: t`HAL-C2 hot-reloads on save while keeping your threads and window state. Mistakes fall back to DefaultShell.`
        }
    ]

    // =========================================================================
    // 1. HERO, and HAL-C2 running with a choice of its shells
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
                    Layout.alignment: Align.VCenter
                    fill: Theme.accent
                }
                Text {
                    text: t`QML SHELLS`
                    format: Text.PlainText
                    color: Theme.accent2Text
                    font.family: Theme.mono
                    font.size: Theme.captionSize
                    font.weight: Font.Medium
                }
            }

            Heading {
                width: parent.width
                level: "hero"
                wide: page.wide
                text: t`Your desktop, your shell`
            }

            Text {
                width: Math.min(parent.width, Theme.measure)
                text: t`HAL-C2's desktop window is a QML file you can rewrite. Drop a shell.qml and an optional theme.json into ~/.config/hal-c2/shell/ and the app reloads live on save, keeping your window state. A broken edit falls back safely to the built-in shell with the error in an overlay.`
                format: Text.PlainText
                color: Theme.textMuted
                font.family: Theme.sans
                font.size: page.wide ? Theme.subtitleSize : Theme.bodySize
                lineHeightMode: Text.FixedHeight
                lineHeight: page.wide ? Theme.subtitleLine : Theme.bodyLine
                wrap: Text.Wrap
            }
        }

        // HAL-C2 itself, running here, with a choice of its shells.
        ShellPreview {
            width: page.width
            windowHeight: page.wide ? 680 : 560
            shell: page.selectedExample
            onPicked: (shell) => page.selectedExample = shell
        }
    }

    // =========================================================================
    // 2. THE SHELL IN THE WINDOW: what it is and its shell.qml
    // =========================================================================
    Rise {
        width: page.width

        Column {
            width: parent.width
            spacing: Theme.l

            Column {
                width: Math.min(parent.width, Theme.measure + 60)
                spacing: Theme.xs

                Text {
                    text: page.activeExample.themeLabel
                    format: Text.PlainText
                    color: Theme.accent2Text
                    font.family: Theme.mono
                    font.size: Theme.captionSize
                    font.weight: Font.Medium
                }

                Heading {
                    width: parent.width
                    level: "display"
                    wide: page.wide
                    headingLevel: 2
                    text: page.activeExample.name
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: page.activeExample.summary
                    format: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrap: Text.Wrap
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Above is HAL-C2's own QML, the file below unchanged, on stand-in data instead of a running HAL-C2. Every folder in apps/desktop-ljos/examples/ is a shell.qml and theme.json pair you can copy into ~/.config/hal-c2/shell/. One isn't here yet: glass-macos uses Qt's native macOS controls, which don't run in a browser.`
                    format: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize - 1
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine - 2
                    wrap: Text.Wrap
                }
            }

            GalleryCode {
                width: parent.width
                visible: page.activeExample.filePath !== ""
                filePath: page.activeExample.filePath
                lang: "qml"
                html: page.activeExample.excerpt.html
                plainText: page.activeExample.excerpt.code
            }
        }
    }

    // =========================================================================
    // 3. WHAT A SHELL CAN USE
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
                    text: t`What a shell can use`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Compose HAL-C2's own UI bricks inside a ShellWindow, or extend DefaultShell and override only the parts you want to change.`
                    format: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrap: Text.Wrap
                }
            }

            // Two-column reference: Root/Bricks/Controls on left, Singletons + theme.json on right.
            Flow {
                width: parent.width
                spacing: page.twoColGap

                // Left column: Root + Bricks + Themed controls
                Column {
                    width: page.halfWidth
                    spacing: Theme.m

                    Panel {
                        width: parent.width
                        padding: Theme.m

                        Column {
                            width: parent.width
                            spacing: Theme.xs

                            Text {
                                text: t`ROOT ELEMENT`
                                format: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 1
                                font.weight: Font.Medium
                            }

                            Text {
                                width: parent.width
                                text: t`ShellWindow or DefaultShell`
                                format: Text.PlainText
                                color: Theme.text
                                font.family: Theme.mono
                                font.size: Theme.bodySize
                                font.weight: Font.DemiBold
                                wrap: Text.Wrap
                            }

                            Text {
                                width: parent.width
                                text: t`ShellWindow gives you a blank window with the theme, error overlay, route, and window commands wired up. DefaultShell keeps the stock layout so you can replace a single slot like navigationPanel or toolbar.`
                                format: Text.PlainText
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.size: Theme.bodySize - 1
                                lineHeightMode: Text.FixedHeight
                                lineHeight: Theme.bodyLine - 2
                                wrap: Text.Wrap
                            }
                        }
                    }

                    Panel {
                        width: parent.width
                        padding: Theme.m

                        Column {
                            width: parent.width
                            spacing: Theme.s

                            Text {
                                text: t`HALC2.BRICKS`
                                format: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 1
                                font.weight: Font.Medium
                            }

                            Flow {
                                width: parent.width
                                spacing: Theme.xs

                                Repeater {
                                    model: page.bricksList
                                    Rectangle {
                                        required property string modelData
                                        width: Math.min(brickTxt.implicitWidth + 16, parent.width)
                                        height: 28
                                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                                        fill: Theme.surfaceRaised
                                        border.color: Theme.divider
                                        border.width: 1

                                        Text {
                                            id: brickTxt
                                            anchors.centerIn: parent
                                            text: modelData
                                            format: Text.PlainText
                                            color: Theme.text
                                            font.family: Theme.mono
                                            font.size: Theme.captionSize - 1
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 1
                                fill: Theme.divider
                            }

                            Text {
                                text: t`THEMED CONTROLS`
                                format: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 1
                                font.weight: Font.Medium
                            }

                            Flow {
                                width: parent.width
                                spacing: Theme.xs

                                Repeater {
                                    model: page.controlsList
                                    Rectangle {
                                        required property string modelData
                                        width: Math.min(ctrlTxt.implicitWidth + 16, parent.width)
                                        height: 28
                                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                                        fill: Theme.surfaceRaised
                                        border.color: Theme.divider
                                        border.width: 1

                                        Text {
                                            id: ctrlTxt
                                            anchors.centerIn: parent
                                            text: modelData
                                            format: Text.PlainText
                                            color: Theme.textMuted
                                            font.family: Theme.mono
                                            font.size: Theme.captionSize - 1
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Right column: Singletons + theme.json excerpt
                Column {
                    width: page.halfWidth
                    spacing: Theme.m

                    Panel {
                        width: parent.width
                        padding: Theme.m

                        Column {
                            width: parent.width
                            spacing: Theme.s

                            Text {
                                text: t`HALC2.SHELL SINGLETONS`
                                format: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.size: Theme.captionSize - 1
                                font.weight: Font.Medium
                            }

                            Repeater {
                                model: page.singletonsList
                                Column {
                                    required property K.Api modelData
                                    required property int index
                                    width: parent.width
                                    spacing: 3

                                    Rectangle {
                                        visible: index > 0
                                        width: parent.width
                                        height: 1
                                        fill: Theme.divider
                                    }

                                    Item {
                                        visible: index > 0
                                        width: 1
                                        height: 4
                                    }

                                    Text {
                                        width: parent.width
                                        text: modelData.api
                                        format: Text.PlainText
                                        color: Theme.accent
                                        font.family: Theme.mono
                                        font.size: Theme.captionSize
                                        font.weight: Font.Medium
                                        wrap: Text.Wrap
                                    }

                                    Text {
                                        width: parent.width
                                        text: modelData.about
                                        format: Text.PlainText
                                        color: Theme.textMuted
                                        font.family: Theme.sans
                                        font.size: Theme.captionSize
                                        lineHeightMode: Text.FixedHeight
                                        lineHeight: Theme.captionLine
                                        wrap: Text.Wrap
                                    }
                                }
                            }
                        }
                    }

                    GalleryCode {
                        width: parent.width
                        compact: true
                        filePath: "~/.config/hal-c2/shell/theme.json"
                        lang: "json"
                        html: Excerpts.shellTheme.html
                        plainText: Excerpts.shellTheme.code
                    }
                }
            }
        }
    }

    // =========================================================================
    // 4. GETTING STARTED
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
                    text: t`Getting started in three steps`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`No build step required. Copy an example into your config directory, tweak it in your editor, and save.`
                    format: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.size: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrap: Text.Wrap
                }
            }

            // 3 numbered step cards.
            Flow {
                width: parent.width
                spacing: Theme.m

                Repeater {
                    model: page.steps

                    Panel {
                        required property K.Point modelData
                        width: page.thirdWidth
                        padding: Theme.m
                        raised: true

                        Column {
                            width: parent.width
                            spacing: Theme.xs

                            Text {
                                text: modelData.mark
                                format: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.size: Theme.captionSize
                                font.weight: Font.Medium
                            }

                            Text {
                                width: parent.width
                                text: modelData.title
                                format: Text.PlainText
                                color: Theme.text
                                font.family: Theme.sans
                                font.size: Theme.subtitleSize
                                font.weight: Font.DemiBold
                                wrap: Text.Wrap
                            }

                            Text {
                                width: parent.width
                                text: modelData.body
                                format: Text.PlainText
                                color: Theme.textMuted
                                font.family: Theme.sans
                                font.size: Theme.bodySize - 1
                                lineHeightMode: Text.FixedHeight
                                lineHeight: Theme.bodyLine - 2
                                wrap: Text.Wrap
                            }
                        }
                    }
                }
            }

            GalleryCode {
                width: parent.width
                filePath: "~/.config/hal-c2/shell/"
                lang: "sh"
                html: Excerpts.shellStart.html
                plainText: Excerpts.shellStart.code
            }

            // Visual theme editor note + next-page actions.
            Panel {
                width: page.width
                padding: page.wide ? Theme.l : Theme.m

                Column {
                    width: parent.width
                    spacing: Theme.m

                    Column {
                        width: Math.min(parent.width, Theme.measure)
                        spacing: Theme.xxs

                        Text {
                            width: parent.width
                            text: t`Prefer not to edit JSON by hand?`
                            format: Text.PlainText
                            color: Theme.text
                            font.family: Theme.sans
                            font.size: Theme.subtitleSize
                            font.weight: Font.DemiBold
                            wrap: Text.Wrap
                        }

                        Text {
                            width: parent.width
                            text: t`Open Settings › Appearance inside HAL-C2 to pick colours role by role, import HAL-C2 or VS Code themes, and export theme.json. Or run vp run theme:qt to pull your current terminal's palette.`
                            format: Text.PlainText
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.size: Theme.bodySize - 1
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.bodyLine - 2
                            wrap: Text.Wrap
                        }
                    }

                    Flow {
                        width: parent.width
                        spacing: Theme.s

                        LinkButton {
                            label: t`Explore plugins`
                            href: "/plugins/"
                            primary: true
                        }

                        LinkButton {
                            label: t`Download HAL-C2`
                            href: "/download/"
                        }
                    }
                }
            }
        }
    }
}
