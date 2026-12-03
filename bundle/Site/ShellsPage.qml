import QtQuick
import Site
import Ljos.Core
import "excerpts.js" as Excerpts

// /shells/ — "Your desktop, your shell"
PageBase {
    id: page

    property string selectedExample: "glass"

    readonly property int twoColGap: wide ? Theme.l : Theme.m
    readonly property real halfWidth: wide ? Math.floor((page.width - twoColGap) / 2) : page.width
    readonly property real thirdWidth: wide ? Math.floor((page.width - 2 * Theme.m) / 3) : page.width

    // Six real examples from apps/desktop-ljos/examples/, using their real
    // theme.json colours for the mini mocks and palette chip rows.
    readonly property var examples: [
        {
            id: "minimal",
            name: t`Minimal`,
            siteShell: "",
            summary: t`The stock dark palette with the title bar moved to the bottom. Copy its theme.json when you want to start from HAL-C2's default colours.`,
            themeLabel: t`Stock dark · 10px`,
            swatches: ["#0a0a0a", "#111111", "#191919", "#346bf1", "#00bc7d"],
            filePath: "examples/minimal/shell.qml",
            excerpt: Excerpts.shellMinimal,
            mock: {
                canvas: "#0a0a0a",
                chrome: "#0a0a0a",
                surface: "#191919",
                sidebar: "#111111",
                border: "#262626",
                text: "#f5f5f5",
                muted: "#818181",
                accent: "#346bf1",
                accent2: "#fe9a00",
                accent3: "#00bc7d",
                radius: 8
            }
        },
        {
            id: "terminal",
            name: t`Terminal`,
            siteShell: "terminal",
            summary: t`Tokyo Night with a top status line (wordmark, prompt mark, counts, and model), mono type, and sharp corners. Built for tiling desktops like Omarchy.`,
            themeLabel: t`Tokyo Night · 4px · mono`,
            swatches: ["#1a1b26", "#14151e", "#7aa2f7", "#9ece6a", "#bb9af7", "#e0af68"],
            filePath: "examples/terminal/shell.qml",
            excerpt: Excerpts.shellTerminal,
            mock: {
                canvas: "#1a1b26",
                chrome: "#14151e",
                surface: "#242637",
                sidebar: "#14151e",
                border: "#3d4461",
                text: "#c0caf5",
                muted: "#747ca0",
                accent: "#7aa2f7",
                accent2: "#bb9af7",
                accent3: "#9ece6a",
                radius: 0
            }
        },
        {
            id: "glass",
            name: t`Glass`,
            siteShell: "glass",
            summary: t`One rounded graphite window with a hairline edge, traffic lights, a translucent sidebar for the compositor to blur behind, and an opaque content column.`,
            themeLabel: t`Graphite glass · blur`,
            swatches: ["#1e1e1e", "#262626", "#3a3a3c", "#0a84ff", "#30d158"],
            filePath: "examples/glass/shell.qml",
            excerpt: Excerpts.shellGlass,
            mock: {
                canvas: "#1e1e1e",
                chrome: "#262626",
                surface: "#2c2c2e",
                sidebar: "#242426",
                border: "#3a3a3c",
                text: "#e6e6e6",
                muted: "#9a9a9a",
                accent: "#0a84ff",
                accent2: "#ffd60a",
                accent3: "#30d158",
                radius: 10
            }
        },
        {
            id: "glass-macos",
            name: t`Glass (macOS)`,
            siteShell: "",
            summary: t`Native macOS shell that follows system light and dark appearance with real traffic lights, Qt Quick macOS controls, and a Liquid Glass sidebar backdrop.`,
            themeLabel: t`Light & dark · Liquid Glass`,
            swatches: Theme.dark
                ? ["#1c1c1e", "#242426", "#0a84ff", "#30d158", "#64b5ff"]
                : ["#fafafa", "#f0f0f2", "#007aff", "#248a3d", "#946000"],
            filePath: "examples/glass-macos/shell.qml",
            excerpt: Excerpts.shellGlassMacos,
            mock: Theme.dark ? {
                canvas: "#1c1c1e",
                chrome: "#242426",
                surface: "#2c2c2e",
                sidebar: "#242426",
                border: "#3a3a3c",
                text: "#f5f5f7",
                muted: "#aeaeb2",
                accent: "#0a84ff",
                accent2: "#ffd60a",
                accent3: "#30d158",
                radius: 10
            } : {
                canvas: "#fafafa",
                chrome: "#f0f0f2",
                surface: "#ffffff",
                sidebar: "#f0f0f2",
                border: "#d8d8dc",
                text: "#1d1d1f",
                muted: "#636366",
                accent: "#007aff",
                accent2: "#946000",
                accent3: "#248a3d",
                radius: 10
            }
        },
        {
            id: "dashboard",
            name: t`Dashboard`,
            siteShell: "dashboard",
            summary: t`Rosé light theme with an icon rail for project scope and settings, plus a widget drawer over the centre for today, calendar, workspace, and thread meters.`,
            themeLabel: t`Rosé dashboard · 18px`,
            swatches: ["#fbf1ed", "#ecd6cc", "#9a3e33", "#c48a3f", "#6f9a6a"],
            filePath: "examples/dashboard/shell.qml",
            excerpt: Excerpts.shellDashboard,
            mock: {
                canvas: "#fbf1ed",
                chrome: "#ecd6cc",
                surface: "#fff7f4",
                sidebar: "#fbf1ed",
                border: "#dfc2b7",
                text: "#4a3733",
                muted: "#86655d",
                accent: "#9a3e33",
                accent2: "#c48a3f",
                accent3: "#6f9a6a",
                radius: 12
            }
        },
        {
            id: "folders",
            name: t`Folders`,
            siteShell: "",
            summary: t`Extends DefaultShell in under forty lines, swapping the navigation panel for a FolderExplorer so you can browse and drop local folders as projects.`,
            themeLabel: t`DefaultShell · active theme`,
            swatches: ["#0a0a0a", "#111111", "#768efb", "#fba919", "#a6d189"],
            filePath: "examples/folders/shell.qml",
            excerpt: Excerpts.shellFolders,
            mock: {
                canvas: "#0d0f14",
                chrome: "#14171f",
                surface: "#1a1e28",
                sidebar: "#14171f",
                border: "#292e3b",
                text: "#f2f3f5",
                muted: "#8a8f99",
                accent: "#768efb",
                accent2: "#fba919",
                accent3: "#a6d189",
                radius: 8
            }
        }
    ]

    readonly property var activeExample: {
        for (var i = 0; i < examples.length; i++) {
            if (examples[i].id === selectedExample)
                return examples[i];
        }
        return examples[0];
    }

    readonly property var bricksList: [
        "TitleBar", "Sidebar", "SettingsNav", "SettingsHost",
        "CentreHost", "Workspace", "GitActions", "Composer",
        "RightPanel", "TerminalDrawer", "ShellTabs", "PluginPages",
        "Notifications"
    ]

    readonly property var controlsList: [
        "ShellCard", "ShellButton", "ShellComboBox", "ShellTextField",
        "ShellMenu", "ShellIcon", "WindowControls"
    ]

    readonly property var singletonsList: [
        { api: "Shell.state.<key>", about: t`Live state published by HAL-C2 (sidebar, composer, workspace, git).` },
        { api: "Shell.dispatch(action, payload)", about: t`Trigger shell actions such as toggling the sidebar or opening settings.` },
        { api: "Theme.palette.color(role, fallback)", about: t`Read any role from theme.json, alongside Theme.radius, Theme.fontUi, and Theme.fontMono.` },
        { api: "Runtime.reload()", about: t`Reload the active shell on demand; saving shell.qml triggers it automatically.` }
    ]

    readonly property var steps: [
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
    // 1. HERO + LIVE SWITCHER ("You're looking at one.")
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
                    text: t`QML SHELLS`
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
                text: t`Your desktop, your shell`
            }

            Text {
                width: Math.min(parent.width, Theme.measure)
                text: t`HAL-C2's desktop window is a QML file you can rewrite. Drop a shell.qml and an optional theme.json into ~/.config/hal-c2/shell/ and the app reloads live on save, keeping your window state. A broken edit falls back safely to the built-in shell with the error in an overlay.`
                textFormat: Text.PlainText
                color: Theme.textMuted
                font.family: Theme.sans
                font.pixelSize: page.wide ? Theme.subtitleSize : Theme.bodySize
                lineHeightMode: Text.FixedHeight
                lineHeight: page.wide ? Theme.subtitleLine : Theme.bodyLine
                wrapMode: Text.Wrap
            }
        }

        // "You're looking at one." interactive switcher
        Panel {
            width: page.width
            padding: page.wide ? Theme.l : Theme.m
            raised: true

            Column {
                width: parent.width
                spacing: Theme.m

                Column {
                    width: parent.width
                    spacing: Theme.xxs

                    Heading {
                        width: parent.width
                        level: "title"
                        headingLevel: 2
                        text: t`You're looking at one.`
                    }

                    Text {
                        width: Math.min(parent.width, Theme.measure)
                        text: t`This website is built with the same Slot and shell model as HAL-C2. Pick a shell below to restyle and reframe this page live — your place on the page stays put.`
                        textFormat: Text.PlainText
                        color: Theme.textMuted
                        font.family: Theme.sans
                        font.pixelSize: Theme.bodySize - 1
                        lineHeightMode: Text.FixedHeight
                        lineHeight: Theme.bodyLine - 2
                        wrapMode: Text.Wrap
                    }
                }

                GallerySwitcher {
                    width: parent.width
                    wide: page.wide
                }
            }
        }
    }

    // =========================================================================
    // 2. EXAMPLE GALLERY (6 examples + tabbed shell.qml code inspector)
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
                    text: t`Six real shells to start from`
                }

                Text {
                    width: Math.min(parent.width, Theme.measure)
                    text: t`Every folder in apps/desktop-ljos/examples/ is a complete shell.qml and theme.json pair you can copy straight into ~/.config/hal-c2/shell/.`
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            // 2-column grid on desktop, 1-column stack on phone.
            Flow {
                width: parent.width
                spacing: page.twoColGap

                Repeater {
                    model: page.examples

                    GalleryExampleCard {
                        required property var modelData
                        width: page.halfWidth
                        example: modelData
                        codeSelected: page.selectedExample === modelData.id
                        onInspectCode: (id) => page.selectedExample = id
                    }
                }
            }

            // Tabbed shell.qml source viewer synced with the gallery cards.
            Column {
                width: parent.width
                spacing: Theme.s

                Flow {
                    width: parent.width
                    spacing: Theme.xs
                    Accessible.role: Accessible.PageTabList
                    Accessible.name: t`Example shell source files`

                    Repeater {
                        model: page.examples

                        Rectangle {
                            id: tab
                            required property var modelData
                            readonly property bool chosen: page.selectedExample === modelData.id

                            width: Math.min(tabLbl.implicitWidth + 24, page.width)
                            height: 36
                            radius: Theme.brackets ? 0 : Theme.radiusSmall
                            color: chosen ? Theme.surfaceSelected
                                : tabMouse.containsMouse ? Theme.surfaceHover : Theme.surface
                            border.color: tab.activeFocus ? Theme.focusRing
                                : chosen ? Theme.accent : Theme.divider
                            border.width: tab.activeFocus ? 2 : 1
                            activeFocusOnTab: true
                            Accessible.role: Accessible.PageTab
                            Accessible.name: modelData.filePath
                            Accessible.selected: chosen
                            Accessible.onPressAction: page.selectedExample = modelData.id
                            Keys.onReturnPressed: page.selectedExample = modelData.id
                            Keys.onSpacePressed: page.selectedExample = modelData.id

                            Text {
                                id: tabLbl
                                anchors.centerIn: parent
                                text: tab.modelData.id
                                textFormat: Text.PlainText
                                color: tab.chosen ? Theme.accent : Theme.textMuted
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize
                                font.weight: tab.chosen ? Font.DemiBold : Font.Normal
                            }

                            MouseArea {
                                id: tabMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.selectedExample = tab.modelData.id
                            }
                        }
                    }
                }

                GalleryCode {
                    width: parent.width
                    filePath: page.activeExample.filePath
                    lang: "qml"
                    html: page.activeExample.excerpt.html
                    plainText: page.activeExample.excerpt.code
                }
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
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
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
                                textFormat: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize - 1
                                font.weight: Font.Medium
                            }

                            Text {
                                width: parent.width
                                text: t`ShellWindow or DefaultShell`
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.family: Theme.mono
                                font.pixelSize: Theme.bodySize
                                font.weight: Font.DemiBold
                                wrapMode: Text.Wrap
                            }

                            Text {
                                width: parent.width
                                text: t`ShellWindow gives you a blank window with the theme, error overlay, route, and window commands wired up. DefaultShell keeps the stock layout so you can replace a single slot like navigationPanel or toolbar.`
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

                    Panel {
                        width: parent.width
                        padding: Theme.m

                        Column {
                            width: parent.width
                            spacing: Theme.s

                            Text {
                                text: t`HALC2.BRICKS`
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
                                    model: page.bricksList
                                    Rectangle {
                                        required property string modelData
                                        width: Math.min(brickTxt.implicitWidth + 16, parent.width)
                                        height: 28
                                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                                        color: Theme.surfaceRaised
                                        border.color: Theme.divider
                                        border.width: 1

                                        Text {
                                            id: brickTxt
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

                            Rectangle {
                                width: parent.width
                                height: 1
                                color: Theme.divider
                            }

                            Text {
                                text: t`THEMED CONTROLS`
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
                                    model: page.controlsList
                                    Rectangle {
                                        required property string modelData
                                        width: Math.min(ctrlTxt.implicitWidth + 16, parent.width)
                                        height: 28
                                        radius: Theme.brackets ? 0 : Theme.radiusSmall
                                        color: Theme.surfaceRaised
                                        border.color: Theme.divider
                                        border.width: 1

                                        Text {
                                            id: ctrlTxt
                                            anchors.centerIn: parent
                                            text: modelData
                                            textFormat: Text.PlainText
                                            color: Theme.textMuted
                                            font.family: Theme.mono
                                            font.pixelSize: Theme.captionSize - 1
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
                                textFormat: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize - 1
                                font.weight: Font.Medium
                            }

                            Repeater {
                                model: page.singletonsList
                                Column {
                                    required property var modelData
                                    required property int index
                                    width: parent.width
                                    spacing: 3

                                    Rectangle {
                                        visible: index > 0
                                        width: parent.width
                                        height: 1
                                        color: Theme.divider
                                    }

                                    Item {
                                        visible: index > 0
                                        width: 1
                                        height: 4
                                    }

                                    Text {
                                        width: parent.width
                                        text: modelData.api
                                        textFormat: Text.PlainText
                                        color: Theme.accent
                                        font.family: Theme.mono
                                        font.pixelSize: Theme.captionSize
                                        font.weight: Font.Medium
                                        wrapMode: Text.Wrap
                                    }

                                    Text {
                                        width: parent.width
                                        text: modelData.about
                                        textFormat: Text.PlainText
                                        color: Theme.textMuted
                                        font.family: Theme.sans
                                        font.pixelSize: Theme.captionSize
                                        lineHeightMode: Text.FixedHeight
                                        lineHeight: Theme.captionLine
                                        wrapMode: Text.Wrap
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
                    textFormat: Text.PlainText
                    color: Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.bodySize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: Theme.bodyLine
                    wrapMode: Text.Wrap
                }
            }

            // 3 numbered step cards.
            Flow {
                width: parent.width
                spacing: Theme.m

                Repeater {
                    model: page.steps

                    Panel {
                        required property var modelData
                        width: page.thirdWidth
                        padding: Theme.m
                        raised: true

                        Column {
                            width: parent.width
                            spacing: Theme.xs

                            Text {
                                text: modelData.mark
                                textFormat: Text.PlainText
                                color: Theme.accent2Text
                                font.family: Theme.mono
                                font.pixelSize: Theme.captionSize
                                font.weight: Font.Medium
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
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Theme.sans
                            font.pixelSize: Theme.subtitleSize
                            font.weight: Font.DemiBold
                            wrapMode: Text.Wrap
                        }

                        Text {
                            width: parent.width
                            text: t`Open Settings › Appearance inside HAL-C2 to pick colours role by role, import HAL-C2 or VS Code themes, and export theme.json. Or run vp run theme:qt to pull your current terminal's palette.`
                            textFormat: Text.PlainText
                            color: Theme.textMuted
                            font.family: Theme.sans
                            font.pixelSize: Theme.bodySize - 1
                            lineHeightMode: Text.FixedHeight
                            lineHeight: Theme.bodyLine - 2
                            wrapMode: Text.Wrap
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
