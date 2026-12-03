.pragma library
// The site's look, in one place: for each shell its colours in both
// schemes, its fonts, its type steps and its shape. Site/Theme.qml gives
// the look of the shell shown to every page as roles, so a page never
// knows which shell frames it; the build writes each table into the
// page's head as CSS custom properties (`--ljos-<role>`), the default
// shell's under `:root` and each other's under
// `[data-ljos-shell-showing]`, for the HTML around the app.
//
// A role's name here is its CSS name: `textMuted` is `--ljos-text-muted`.
//
// `light` and `dark` are the HAL shell's, the one every page is written
// in. They are HAL-C2's own stock palette, with the mark's colours on
// top: its blue (#768efb, "C2") for what is picked and pressed, its
// amber (#fba919, "HAL-") as the second colour, and the avatar's pink
// and violet for the odd glint. Calm surfaces, one bright edge.

// Highlighted code, which every look shares and tints with its own
// ground (`bg`).
var codeDark = {
    bg: "#101216",
    fg: "#e6e8ee",
    selection: "#2a3560",
    gutter: "#7d8494",
    "diagnostic-error": "#ff7b72",
    "diagnostic-warning": "#e3b341",
    keyword: "#c4a6ff",
    string: "#a6d189",
    number: "#fbb94a",
    bool: "#fbb94a",
    null: "#fbb94a",
    regexp: "#f78fc6",
    comment: "#8a91a0",
    typeName: "#8ea1fc",
    propertyName: "#6fd0c8",
    variableName: "#e6e8ee",
    function: "#9fb2ff",
    operator: "#c3c7d0",
    punctuation: "#aeb3bd",
    meta: "#e8bf6a",
    invalid: "#ff8a80",
    topic: "#fbb94a"
};
var codeLight = {
    bg: "#f1f2f4",
    fg: "#1a1c1f",
    selection: "#d6deff",
    gutter: "#686d77",
    "diagnostic-error": "#b23c37",
    "diagnostic-warning": "#7f5a00",
    keyword: "#7a3fb8",
    string: "#3a7212",
    number: "#a04800",
    bool: "#a04800",
    null: "#a04800",
    regexp: "#a8224f",
    comment: "#646a74",
    typeName: "#2f4ac0",
    propertyName: "#0c6b6f",
    variableName: "#1a1c1f",
    function: "#3150b8",
    operator: "#545862",
    punctuation: "#545862",
    meta: "#805300",
    invalid: "#b3261e",
    topic: "#9a4400"
};
function code(table, bg) {
    return Object.assign({}, table, { bg: bg });
}

var light = {
    canvas: "#f7f7f5",
    surface: "#fbfbfa",
    surfaceRaised: "#ffffff",
    surfaceHover: "#eeeeea",
    surfacePressed: "#e5e5e0",
    surfaceSelected: "#e3e8ff",
    border: "#85878d",
    divider: "#ddddd8",
    focus: "#2f4ac0",
    accent: "#3451d1",
    accentHover: "#2d47bd",
    accentPressed: "#263da6",
    textOnAccent: "#ffffff",
    text: "#1a1c1f",
    textMuted: "#565a62",
    link: "#2f4ac0",
    danger: "#b3261e",
    accent2: "#fba919",
    accent2Text: "#8a5300",
    accent3: "#c2378a",
    glow: "#00000000",
    // The hero's wash: a soft field from the mark's blue to its violet.
    washStart: "#1f768efb",
    washEnd: "#1aac75fa",
    shadow: "#1f1a1c1f",
    onCanvasStrong: "#121416",
    scrim: "#52000000",
    // A pictured window's stage, edge, shadow and the window itself.
    stage: "#e6e6e2",
    stageEdge: "#b4b5b8",
    stageShadow: "#1f000000",
    paper: "#ffffff",
    code: codeLight
};

var dark = {
    canvas: "#0d0e11",
    surface: "#14161a",
    surfaceRaised: "#1a1d22",
    surfaceHover: "#1f2228",
    surfacePressed: "#262a31",
    surfaceSelected: "#1b2348",
    border: "#5d6472",
    divider: "#262a31",
    focus: "#8ea1fc",
    accent: "#768efb",
    accentHover: "#8ea1fc",
    accentPressed: "#5f78f0",
    textOnAccent: "#0d0e11",
    text: "#f2f3f5",
    textMuted: "#a3a8b3",
    link: "#9aabff",
    danger: "#ff7b72",
    accent2: "#fba919",
    accent2Text: "#fbb94a",
    accent3: "#f76eb8",
    glow: "#26768efb",
    washStart: "#38768efb",
    washEnd: "#2aac75fa",
    shadow: "#66000000",
    onCanvasStrong: "#ffffff",
    scrim: "#99000000",
    stage: "#111318",
    stageEdge: "#3a3f4a",
    stageShadow: "#80000000",
    paper: "#14161a",
    code: code(codeDark, "#101216")
};

// Terminal: Tokyo Night, as HAL-C2's terminal example shell wears it;
// in the light, Tokyo Night Day.
var terminalDark = {
    canvas: "#1a1b26",
    surface: "#1f2130",
    surfaceRaised: "#24283b",
    surfaceHover: "#2a2e44",
    surfacePressed: "#323752",
    surfaceSelected: "#2b3555",
    border: "#5b6390",
    divider: "#2c3048",
    focus: "#7aa2f7",
    accent: "#7aa2f7",
    accentHover: "#93b4fa",
    accentPressed: "#6290f0",
    textOnAccent: "#1a1b26",
    text: "#c0caf5",
    textMuted: "#9aa3c7",
    link: "#7dcfff",
    danger: "#f7768e",
    accent2: "#9ece6a",
    accent2Text: "#9ece6a",
    accent3: "#bb9af7",
    glow: "#1f7aa2f7",
    washStart: "#1fbb9af7",
    washEnd: "#1a7aa2f7",
    shadow: "#00000000",
    onCanvasStrong: "#d5dcfa",
    scrim: "#b31a1b26",
    stage: "#16161e",
    stageEdge: "#3b4261",
    stageShadow: "#66000000",
    paper: "#1a1b26",
    code: Object.assign({}, codeDark, {
        bg: "#16161e",
        fg: "#c0caf5",
        keyword: "#bb9af7",
        string: "#9ece6a",
        number: "#ff9e64",
        bool: "#ff9e64",
        null: "#ff9e64",
        comment: "#7a82a8",
        typeName: "#2ac3de",
        propertyName: "#73daca",
        variableName: "#c0caf5",
        function: "#7aa2f7"
    })
};
var terminalLight = {
    canvas: "#e1e2e7",
    surface: "#e9e9ed",
    surfaceRaised: "#f4f4f7",
    surfaceHover: "#d8d9e0",
    surfacePressed: "#cfd0d9",
    surfaceSelected: "#c8d3f5",
    border: "#6b7394",
    divider: "#c4c8da",
    focus: "#2e5fc9",
    accent: "#2e5fc9",
    accentHover: "#2753b3",
    accentPressed: "#20479c",
    textOnAccent: "#ffffff",
    text: "#2f3549",
    textMuted: "#535b7a",
    link: "#2556b8",
    danger: "#b3264a",
    accent2: "#3f6a15",
    accent2Text: "#3f6a15",
    accent3: "#7240c4",
    glow: "#00000000",
    washStart: "#147240c4",
    washEnd: "#142e5fc9",
    shadow: "#00000000",
    onCanvasStrong: "#1c2033",
    scrim: "#662f3549",
    stage: "#d0d2dc",
    stageEdge: "#9699b0",
    stageShadow: "#1f000000",
    paper: "#e9e9ed",
    code: code(codeLight, "#e9e9ed")
};

// Glass: graphite and translucent at night, as the glass example shell
// is; by day, the macOS glass one.
var glassDark = {
    canvas: "#161618",
    surface: "#1e1e20",
    surfaceRaised: "#2a2a2d",
    surfaceHover: "#2f2f33",
    surfacePressed: "#38383c",
    surfaceSelected: "#0a2f57",
    border: "#6c6c72",
    divider: "#2c2c2f",
    focus: "#409cff",
    // #0a84ff is macOS's dark accent, but white on it is 3.6:1: a
    // shade darker keeps button labels at 4.5:1 and still reads on the canvas.
    accent: "#0073e6",
    accentHover: "#0066d6",
    accentPressed: "#005bbf",
    textOnAccent: "#ffffff",
    text: "#ececee",
    textMuted: "#a1a1a8",
    link: "#64b0ff",
    danger: "#ff6961",
    accent2: "#64d2ff",
    accent2Text: "#64d2ff",
    accent3: "#bf5af2",
    glow: "#14ffffff",
    washStart: "#2a0a84ff",
    washEnd: "#1fbf5af2",
    shadow: "#80000000",
    onCanvasStrong: "#ffffff",
    scrim: "#99000000",
    stage: "#101012",
    stageEdge: "#3a3a3e",
    stageShadow: "#99000000",
    paper: "#262626",
    code: code(codeDark, "#18181a")
};
var glassLight = {
    canvas: "#eeeef1",
    surface: "#f6f6f8",
    surfaceRaised: "#ffffff",
    surfaceHover: "#e6e6ea",
    surfacePressed: "#dcdce1",
    surfaceSelected: "#d9e9ff",
    border: "#86868c",
    divider: "#dadade",
    focus: "#0062cc",
    accent: "#0066d6",
    accentHover: "#005bbf",
    accentPressed: "#0050a8",
    textOnAccent: "#ffffff",
    text: "#1d1d1f",
    textMuted: "#5c5c61",
    link: "#0060c7",
    danger: "#c4001a",
    accent2: "#0071a4",
    accent2Text: "#00638f",
    accent3: "#8a2bb3",
    glow: "#00000000",
    washStart: "#1a0a84ff",
    washEnd: "#14bf5af2",
    shadow: "#26000000",
    onCanvasStrong: "#000000",
    scrim: "#52000000",
    stage: "#dedee3",
    stageEdge: "#b0b0b6",
    stageShadow: "#26000000",
    paper: "#fafafa",
    code: code(codeLight, "#f2f2f4")
};

// Dashboard: the Rosé dashboard example shell, warm and light; at
// night, a rosé dusk.
var dashboardLight = {
    canvas: "#fbf1ed",
    surface: "#fff7f4",
    surfaceRaised: "#fffaf8",
    surfaceHover: "#f2dcd5",
    surfacePressed: "#ecd0c7",
    surfaceSelected: "#f6dcd6",
    border: "#9a7b73",
    divider: "#e8cfc6",
    focus: "#9a3e33",
    accent: "#9a3e33",
    accentHover: "#88352b",
    accentPressed: "#762d24",
    textOnAccent: "#fff4f0",
    text: "#4a3733",
    textMuted: "#7a5c55",
    link: "#8f3a30",
    danger: "#a83c30",
    accent2: "#4f7a4a",
    accent2Text: "#3f6a3a",
    accent3: "#a0702c",
    glow: "#00000000",
    washStart: "#1f9a3e33",
    washEnd: "#1fc48a3f",
    shadow: "#1f4a3733",
    onCanvasStrong: "#3a2925",
    scrim: "#524a3733",
    stage: "#ecd6cc",
    stageEdge: "#c9a89c",
    stageShadow: "#1f4a3733",
    paper: "#fbf1ed",
    code: code(codeLight, "#f7e9e3")
};
var dashboardDark = {
    canvas: "#1c1517",
    surface: "#241b1e",
    surfaceRaised: "#2c2225",
    surfaceHover: "#33282b",
    surfacePressed: "#3c2f33",
    surfaceSelected: "#43262a",
    border: "#7d6469",
    divider: "#382b2f",
    focus: "#eba79c",
    accent: "#eba79c",
    accentHover: "#f2bbb2",
    accentPressed: "#df9286",
    textOnAccent: "#1c1517",
    text: "#f3e4e0",
    textMuted: "#bfa6a0",
    link: "#f0b3a9",
    danger: "#ff8a7a",
    accent2: "#a3cf9a",
    accent2Text: "#a3cf9a",
    accent3: "#e6b673",
    glow: "#14eba79c",
    washStart: "#29eba79c",
    washEnd: "#1fe6b673",
    shadow: "#66000000",
    onCanvasStrong: "#fff3ef",
    scrim: "#991c1517",
    stage: "#171113",
    stageEdge: "#4a3a3e",
    stageShadow: "#80000000",
    paper: "#241b1e",
    code: code(codeDark, "#1f1719")
};

// The families each shell sets its words in: HAL-C2's own faces (DM Sans
// and JetBrains Mono, bundle/assets/fonts, declared in the head) first
// and the system's after them, so a face that has not come yet only
// changes how the words look, never what they say.
var systemSans = "system-ui, -apple-system, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif";
var systemMono = "ui-monospace, SFMono-Regular, Menlo, Consolas, 'Liberation Mono', monospace";
var families = {
    sans: "'DM Sans', " + systemSans,
    mono: "'JetBrains Mono', " + systemMono
};

// Type steps, each [size, line] in pixels; `hero` and `display` are
// set in the display family, the rest in the sans.
var looks = {
    hal: {
        light: light,
        dark: dark,
        fonts: { display: families.sans, sans: families.sans, mono: families.mono, displayWeight: 600, displayTracking: -1.4, displayUpper: false },
        type: {
            hero: [60, 66], compactHero: [38, 44], display: [44, 52], compactDisplay: [32, 38],
            headline: [30, 38], title: [22, 30], subtitle: [19, 30], body: [17, 28],
            caption: [13, 20], ui: [14, 20], code: [14, 22]
        },
        shape: { radiusSmall: 8, radius: 12, radiusLarge: 18, brackets: false, shadowBlur: 48, shadowY: 16 }
    },
    terminal: {
        light: terminalLight,
        dark: terminalDark,
        fonts: { display: families.mono, sans: families.mono, mono: families.mono, displayWeight: 600, displayTracking: -0.5, displayUpper: false },
        type: {
            hero: [44, 52], compactHero: [30, 38], display: [34, 42], compactDisplay: [26, 34],
            headline: [24, 32], title: [18, 26], subtitle: [16, 26], body: [15, 25],
            caption: [12, 18], ui: [13, 18], code: [13, 20]
        },
        shape: { radiusSmall: 0, radius: 2, radiusLarge: 4, brackets: true, shadowBlur: 0, shadowY: 0 }
    },
    glass: {
        light: glassLight,
        dark: glassDark,
        fonts: { display: families.sans, sans: families.sans, mono: families.mono, displayWeight: 600, displayTracking: -1.0, displayUpper: false },
        type: {
            hero: [52, 60], compactHero: [36, 42], display: [40, 48], compactDisplay: [30, 36],
            headline: [28, 36], title: [20, 28], subtitle: [17, 26], body: [16, 26],
            caption: [12, 18], ui: [13, 18], code: [13, 20]
        },
        shape: { radiusSmall: 8, radius: 12, radiusLarge: 20, brackets: false, shadowBlur: 40, shadowY: 12 }
    },
    dashboard: {
        light: dashboardLight,
        dark: dashboardDark,
        fonts: { display: families.sans, sans: families.sans, mono: families.mono, displayWeight: 700, displayTracking: -0.8, displayUpper: false },
        type: {
            hero: [48, 56], compactHero: [34, 40], display: [38, 46], compactDisplay: [28, 36],
            headline: [26, 34], title: [19, 26], subtitle: [17, 26], body: [16, 26],
            caption: [12, 18], ui: [13, 18], code: [13, 20]
        },
        shape: { radiusSmall: 10, radius: 16, radiusLarge: 24, brackets: false, shadowBlur: 32, shadowY: 10 }
    }
};
