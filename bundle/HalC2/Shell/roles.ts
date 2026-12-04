// How the site's stand-in Theme resolves a role's colour: a port of HAL-C2's
// apps/desktop-ljos/shell/src/theme/roles.rs (and theme.rs's
// parse_css_color) at 01c608f6a5, so a shell in a window draws what it draws
// in HAL-C2. Site-owned: scripts/vendor-hal-c2.mjs does not write it.
//
// Both theme files (the standard one and a shell's theme.json) are CSS:
// hex puts alpha last (#rrggbbaa). Ljós puts it first (#aarrggbb), so every
// colour a palette gives is turned round before Ljós sees it. A brick's own
// fallback is Ljós's already and is left alone.

import type { Palette } from "./palette.ts";

// Red, green, blue and alpha, each 0..1.
type Rgba = readonly [number, number, number, number];

// The other name of a role that has two: a newer one and the one themes
// already set.
const renames: { readonly [role: string]: string } = {
    ink: "text",
    text: "ink",
    inkTertiary: "textMuted",
    textMuted: "inkTertiary",
    destructive: "error",
    error: "destructive",
    popover: "surfaceOverlay",
    surfaceOverlay: "popover"
};

// A role derived from others when a palette leaves it out: `a` mixed
// `amount` of the way to `b`, or a copy of `a` (no `b`).
interface Derivation {
    readonly a: string;
    readonly b: string | null;
    readonly amount: number;
}
const derivations: { readonly [role: string]: Derivation } = {
    inkSecondary: { a: "ink", b: "inkTertiary", amount: 0.5 },
    borderStrong: { a: "border", b: "ink", amount: 0.12 },
    inset: { a: "codeBackground", b: null, amount: 0 },
    inputSurface: { a: "surface", b: null, amount: 0 },
    accentText: { a: "accent", b: null, amount: 0 },
    diffAddedSurface: { a: "canvas", b: "diffAdded", amount: 0.14 },
    diffRemovedSurface: { a: "canvas", b: "diffRemoved", amount: 0.14 }
};

// A CSS hex colour, or null for anything else.
function parse(value: string): Rgba | null {
    const v = value.trim();
    if (!/^#([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(v)) return null;
    const digits = v.length <= 5 ? Array.from(v.slice(1), d => d + d).join("") : v.slice(1);
    const at = (i: number): number => parseInt(digits.slice(i * 2, i * 2 + 2), 16) / 255;
    return [at(0), at(1), at(2), digits.length === 8 ? at(3) : 1];
}

// A colour as Ljós reads one: #rrggbb when solid, #aarrggbb when not.
function hex(color: Rgba): string {
    const byte = (c: number): string => Math.round(Math.min(1, Math.max(0, c)) * 255).toString(16).padStart(2, "0");
    const rgb = byte(color[0]) + byte(color[1]) + byte(color[2]);
    return "#" + (color[3] >= 1 ? "" : byte(color[3])) + rgb;
}

// A role a palette names, under either of its names.
function named(palette: Palette, role: string): Rgba | null {
    const own = (r: string): Rgba | null => (r in palette ? parse(palette[r]) : null);
    return own(role) ?? (role in renames ? own(renames[role]) : null);
}

function mix(from: Rgba, to: Rgba, amount: number): Rgba {
    const at = (i: number): number => from[i] + (to[i] - from[i]) * amount;
    return [at(0), at(1), at(2), at(3)];
}

function derive(recipe: Derivation, lookup: (role: string) => Rgba | null): Rgba | null {
    const first = lookup(recipe.a);
    if (first === null) return null;
    if (recipe.b === null) return first;
    const second = lookup(recipe.b);
    return second === null ? null : mix(first, second, recipe.amount);
}

// A role in one palette alone: named, or derived from what it names.
function resolveIn(palette: Palette, role: string): Rgba | null {
    const recipe = derivations[role];
    return named(palette, role) ?? (recipe ? derive(recipe, r => named(palette, r)) : null);
}

// Hue (0..1, 0 for a grey), saturation and lightness.
function toHsl(r: number, g: number, b: number): [number, number, number] {
    const max = Math.max(r, g, b);
    const min = Math.min(r, g, b);
    const lightness = (max + min) / 2;
    const delta = max - min;
    if (delta === 0) return [0, 0, lightness];
    const saturation = delta / (1 - Math.abs(2 * lightness - 1));
    const sector = max === r ? ((((g - b) / delta) % 6) + 6) % 6 : max === g ? (b - r) / delta + 2 : (r - g) / delta + 4;
    return [sector / 6, saturation, lightness];
}

function fromHsl(hue: number, saturation: number, lightness: number): [number, number, number] {
    const chroma = (1 - Math.abs(2 * lightness - 1)) * saturation;
    const sector = hue * 6;
    const x = chroma * (1 - Math.abs((sector % 2) - 1));
    const rgb: [number, number, number][] = [[chroma, x, 0], [x, chroma, 0], [0, chroma, x], [0, x, chroma], [x, 0, chroma], [chroma, 0, x]];
    const [r, g, b] = rgb[Math.min(5, Math.floor(sector))];
    const m = lightness - chroma / 2;
    return [r + m, g + m, b + m];
}

// `color` deepened until white text on it reads at 4.5:1 (WCAG AA): what a
// destructive button is filled with when no palette names destructiveFill.
function deepenedUnderWhite(color: Rgba): Rgba {
    const channel = (c: number): number => (c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4));
    const contrast = ([r, g, b]: readonly number[]): number => 1.05 / (0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b) + 0.05);
    const [hue, saturation, start] = toHsl(color[0], color[1], color[2]);
    let lightness = start;
    let fill: readonly number[] = [color[0], color[1], color[2]];
    while (lightness > 0 && contrast(fill) < 4.5) {
        lightness = Math.max(0, lightness - 0.01);
        fill = fromHsl(hue, saturation, lightness);
    }
    return [fill[0], fill[1], fill[2], 1];
}

// A role's colour: the shell's theme file first, then the base theme. A
// derived role the file leaves out still follows the file when it sets what
// the role is made of. null where neither has it.
function resolve(shell: Palette, base: Palette, light: boolean, role: string): Rgba | null {
    const own = named(shell, role);
    if (own !== null) return own;
    const destructiveFill = role === "destructiveFill";
    const shellError = destructiveFill ? named(shell, "error") : null;
    if (shellError !== null) return deepenedUnderWhite(shellError);
    const recipe = derivations[role];
    if (recipe && (named(shell, recipe.a) !== null || (recipe.b !== null && named(shell, recipe.b) !== null))) {
        const derived = derive(recipe, r => resolve(shell, base, light, r));
        if (derived !== null) return derived;
    }
    const found = resolveIn(base, role);
    if (found !== null) return found;
    const baseError = destructiveFill ? resolveIn(base, "error") : null;
    if (baseError !== null) return deepenedUnderWhite(baseError);
    // What dims the window behind a dialog, when no palette says.
    if (role === "scrim") return light ? [0x14 / 255, 0x16 / 255, 0x1a / 255, 82 / 255] : [0, 0, 0, 143 / 255];
    return null;
}

// A role's colour as Ljós reads it, or `fallback` (a brick's own, left as
// it is) where neither palette has it: ThemeStore's `color`.
export function color(shell: Palette, base: Palette, light: boolean, role: string, fallback: string): string {
    const found = resolve(shell, base, light, role);
    return found === null ? fallback : hex(found);
}
