.pragma library
// The site's look, in one place: its colours in both schemes, its fonts,
// its type steps and its shape. Site/Theme.qml gives it to every page as
// roles; the build writes the colours into the page's head as CSS custom
// properties (`--ljos-<role>`) for the HTML around the app.
//
// A role's name here is its CSS name: `textMuted` is `--ljos-text-muted`.
//
// `light` and `dark` are HAL-C2's own stock palette, with the mark's colours on
// top: its blue (#768efb, "C2") for what is picked and pressed, its
// amber (#fba919, "HAL-") as the second colour, and the avatar's pink
// and violet for the odd glint. Calm surfaces, one bright edge.

// Highlighted code, in each scheme, tinted with its ground (`bg`).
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
    accent3: "#b22a7c",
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

// The families the site sets its words in: HAL-C2's own faces (DM Sans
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
var look = {
    light: light,
    dark: dark,
    fonts: { display: families.sans, sans: families.sans, mono: families.mono, displayWeight: 600, displayTracking: -1.4, displayUpper: false },
    type: {
        hero: [60, 66], compactHero: [38, 44], display: [44, 52], compactDisplay: [32, 38],
        headline: [30, 38], title: [22, 30], subtitle: [19, 30], body: [17, 28],
        caption: [13, 20], ui: [14, 20], code: [14, 22]
    },
    shape: { radiusSmall: 8, radius: 12, radiusLarge: 18, brackets: false, shadowBlur: 48, shadowY: 16 }
};
