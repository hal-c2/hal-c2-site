// `mise run vendor-hal-c2`: copies HAL-C2's own QML (the bricks the site runs
// for real, starting from the ones named below) into bundle/HalC2/Bricks/,
// at the commit hal-c2.sha names, with everything they use from the same
// folder. It reads git objects only (`git show`), so the checkout it reads
// (HAL_C2_DIR, by default ~/dev/hal-c2) is left as it is. The copies are
// HAL-C2's; change them there, not here. It also writes the MC's core node
// types (their `spec`s, from apps/server-ex/lib/hal_c2/flows/nodes/) into
// bundle/HalC2/Shell/nodeTypes.ts. The rest of HalC2.Shell is the site's
// stand-in (bundle/HalC2/Shell/), the controllers the bricks would talk to.
import { execFileSync } from "node:child_process";
import { mkdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const here = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const repo = process.env.HAL_C2_DIR ?? join(process.env.HOME ?? "", "dev/hal-c2");
const pin = readFileSync(join(here, "hal-c2.sha"), "utf8").trim();
const from = "packages/qml/HalC2/Bricks";
const out = join(here, "bundle/HalC2/Bricks");
// HAL-C2's example shells (apps/desktop-ljos/examples), each a shell.qml
// and its theme.json, copied whole into bundle/HalC2/Examples/<name>/.
const examplesFrom = "apps/desktop-ljos/examples";
// Not glass-macos: its toolbar button imports QtQuick.Controls.macOS,
// which ljos-web does not provide (hal-c2/ljos-web#313).
const examples = ["minimal", "dashboard", "glass", "terminal", "folders"];
const examplesOut = join(here, "bundle/HalC2/Examples");
// The bricks the site runs: the node editor and its inspector, HAL-C2's
// built-in shell, and whatever the example shells are made of.
const roots = ["NodeEditor", "NodeInspector", "DefaultShell"];

const git = (...args) => execFileSync("git", ["-C", repo, ...args], { encoding: "utf8", maxBuffer: 64 << 20 });
const listed = new Set(git("ls-tree", "-r", "--name-only", pin, from).split("\n").filter(Boolean).map((p) => p.slice(from.length + 1)));
const show = (path) => git("show", `${pin}:${from}/${path}`);

const exampleFiles = new Map();
for (const name of examples)
  for (const path of git("ls-tree", "-r", "--name-only", pin, `${examplesFrom}/${name}`).split("\n").filter(Boolean))
    exampleFiles.set(path.slice(examplesFrom.length + 1), git("show", `${pin}:${path}`));

const files = new Map();
const assets = new Set();
const queue = roots.map((r) => `${r}.qml`);
for (const [path, text] of exampleFiles)
  if (path.endsWith(".qml"))
    for (const m of text.matchAll(/\b([A-Z][A-Za-z0-9]+)\b/g)) if (listed.has(`${m[1]}.qml`)) queue.push(`${m[1]}.qml`);
while (queue.length) {
  const path = queue.shift();
  if (files.has(path)) continue;
  const text = show(path);
  files.set(path, text);
  const base = dirname(path);
  // Types of the same folder (a word that starts with a capital and opens a
  // block, or is named as a type), and scripts it imports.
  for (const m of text.matchAll(/\b([A-Z][A-Za-z0-9]+)\b/g)) {
    const f = `${m[1]}.qml`;
    if (path.endsWith(".qml") && listed.has(f) && !files.has(f)) queue.push(f);
  }
  for (const m of text.matchAll(/^\s*(?:import|\.import)\s+"([^"]+\.js)"/gm)) {
    const f = join(base, m[1]);
    if (listed.has(f)) queue.push(f);
  }
  // A brick a script names for a Loader (js/settingsPages.js's `brick`),
  // and a file a brick loads by its path (a font, a picture).
  if (path.endsWith(".js"))
    for (const m of text.matchAll(/"([A-Z][A-Za-z0-9]+)"/g)) if (listed.has(`${m[1]}.qml`)) queue.push(`${m[1]}.qml`);
  for (const m of text.matchAll(/"([\w./-]+\.(?:woff2?|ttf|otf|png|svg|jpg|webp))"/g)) {
    const f = join(base, m[1]);
    if (listed.has(f) && !files.has(f)) assets.add(f);
  }
}

rmSync(out, { recursive: true, force: true });
for (const [path, text] of files) {
  mkdirSync(dirname(join(out, path)), { recursive: true });
  writeFileSync(join(out, path), text);
}
for (const path of assets) {
  mkdirSync(dirname(join(out, path)), { recursive: true });
  writeFileSync(join(out, path), execFileSync("git", ["-C", repo, "show", `${pin}:${from}/${path}`], { maxBuffer: 64 << 20 }));
}
const types = [...files.keys()].filter((p) => p.endsWith(".qml") && !p.includes("/")).map((p) => p.slice(0, -4)).sort();
writeFileSync(join(out, "qmldir"), [`module HalC2.Bricks`, ...types.map((t) => `${t} 1.0 ${t}.qml`), ""].join("\n"));
writeFileSync(join(out, "SOURCE"), `HAL-C2 ${pin}\n${from}\nCopied by scripts/vendor-hal-c2.mjs; change them in HAL-C2, not here.\n`);
rmSync(examplesOut, { recursive: true, force: true });
for (const [path, text] of exampleFiles) {
  mkdirSync(dirname(join(examplesOut, path)), { recursive: true });
  writeFileSync(join(examplesOut, path), text);
}
writeFileSync(join(examplesOut, "SOURCE"), `HAL-C2 ${pin}\n${examplesFrom}\nCopied by scripts/vendor-hal-c2.mjs; change them in HAL-C2, not here.\n`);
console.log(`vendor-hal-c2: ${files.size} files from ${pin.slice(0, 10)}:\n  ${[...files.keys()].sort().join("\n  ")}`);

// The native modules the bricks import, as HAL-C2's own QML tests stand them
// in (apps/mobile-qt/tests/imports): qml-ghostty's Terminal, and HalC2.Shell's
// singletons and types. Shell and Theme are the site's own (bundle/HalC2/
// Shell/Shell.qml, Theme.qml): the state a reader sees, and the site's look.
const standIns = "apps/mobile-qt/tests/imports";
const siteOwn = new Set(["Shell.qml", "Theme.qml"]);
const shellOut = join(here, "bundle/HalC2/Shell");
const ghosttyOut = join(here, "bundle/Ghostty");
const note = (path) => `HAL-C2 ${pin}\n${standIns}/${path}\nCopied by scripts/vendor-hal-c2.mjs; change them in HAL-C2, not here.\n`;
rmSync(ghosttyOut, { recursive: true, force: true });
mkdirSync(ghosttyOut, { recursive: true });
for (const path of git("ls-tree", "-r", "--name-only", pin, `${standIns}/Ghostty`).split("\n").filter(Boolean))
  writeFileSync(join(ghosttyOut, path.slice(`${standIns}/Ghostty/`.length)), git("show", `${pin}:${path}`));
writeFileSync(join(ghosttyOut, "SOURCE"), note("Ghostty"));
const shellQmldir = [];
for (const path of git("ls-tree", "-r", "--name-only", pin, `${standIns}/HalC2/Shell`).split("\n").filter(Boolean)) {
  const name = path.slice(`${standIns}/HalC2/Shell/`.length);
  if (name === "qmldir") shellQmldir.push(...git("show", `${pin}:${path}`).split("\n").filter(Boolean));
  else if (!siteOwn.has(name)) writeFileSync(join(shellOut, name), git("show", `${pin}:${path}`));
}
// What neither those nor the site stand in for, generated from HAL-C2's own
// description of its native types (apps/desktop-ljos/shell/ljostypes.json):
// each type the bricks name, as an inert object with its members, and the
// types those hold. QtWebEngine is the same (ljos-web has none yet).
const described = JSON.parse(git("show", `${pin}:apps/desktop-ljos/shell/ljostypes.json`));
const brickText = [...files.values(), ...[...exampleFiles].filter(([p]) => p.endsWith(".qml")).map(([, t]) => t)].join("\n");
const valueTypes = { int: "int", real: "real", double: "real", bool: "bool", string: "string", color: "color", url: "url", rect: "rect", size: "size", font: "font" };
const defaults = { int: "0", real: "0", bool: "false", string: '""', color: '"transparent"', url: '""' };
const returns = { int: "0", real: "0", double: "0", bool: "false", string: '""', url: '""' };
function generated(uri, have) {
  const types = described.modules.find((m) => m.uri === uri).types;
  const byName = new Map(types.map((t) => [t.name, t]));
  const wanted = types.filter((t) => !have.has(t.name) && new RegExp(`\\b${t.name}\\b`).test(brickText)).map((t) => t.name);
  const made = new Map();
  while (wanted.length) {
    const name = wanted.shift();
    if (made.has(name) || have.has(name)) continue;
    const t = byName.get(name);
    const enums = new Set(t.enums.map((e) => e.name));
    const lines = [];
    for (const e of t.enums) lines.push(`    enum ${e.name} {\n${e.keys.map(([k, v]) => `        ${k} = ${v}`).join(",\n")}\n    }`);
    for (const p of t.properties) {
      const ro = p.readonly ? "readonly " : "";
      if (byName.has(p.type) && !p.list && (p.group || p.readonly)) {
        wanted.push(p.type);
        lines.push(`    ${ro}property ${p.type} ${p.name}: ${p.type} {}`);
      } else if (enums.has(p.type) || p.kind === "enum") lines.push(`    ${ro}property int ${p.name}: 0`);
      else if (!p.list && valueTypes[p.type]) lines.push(`    ${ro}property ${valueTypes[p.type]} ${p.name}${defaults[valueTypes[p.type]] ? `: ${defaults[valueTypes[p.type]]}` : ""}`);
      else lines.push(`    ${ro}property var ${p.name}: null`);
    }
    // A native signal named as a property's change signal is that signal
    // here (an inert object never sends it with what it carries).
    const changes = new Set(t.properties.map((p) => `${p.name}Changed`));
    for (const g of t.signals.filter((g) => !changes.has(g.name))) lines.push(`    signal ${g.name}(${g.parameters.map((a, i) => `${a.type in valueTypes ? valueTypes[a.type] : "var"} ${a.name || `a${i}`}`).join(", ")})`);
    for (const m of t.methods) {
      const body = returns[m.returnType] ? ` return ${returns[m.returnType]}; ` : "";
      lines.push(`    function ${m.name}(${m.parameters.map((a, i) => a.name || `a${i}`).join(", ")}) {${body}}`);
    }
    const base = t.base === "Item" || t.base === "PaintedItem" ? "Item" : "QtObject";
    made.set(name, {
      singleton: t.singleton,
      text: `${t.singleton ? "pragma Singleton\n" : ""}import QtQuick\n\n// ${uri}'s ${name}, inert: generated by scripts/vendor-hal-c2.mjs from\n// HAL-C2's ljostypes.json at ${pin.slice(0, 10)}. Do not edit.\n${base} {\n${lines.join("\n")}\n}\n`,
    });
  }
  return made;
}
const shellHave = new Set([...shellQmldir.map((l) => l.split(/\s+/)).map((w) => (w[0] === "singleton" ? w[1] : w[0]))]);
for (const [name, { singleton, text }] of generated("HalC2.Shell", shellHave)) {
  writeFileSync(join(shellOut, `${name}.qml`), text);
  shellQmldir.push(`${singleton ? "singleton " : ""}${name} 1.0 ${name}.qml`);
}
const webOut = join(here, "bundle/QtWebEngine");
rmSync(webOut, { recursive: true, force: true });
mkdirSync(webOut, { recursive: true });
const web = generated("QtWebEngine", new Set());
for (const [name, { text }] of web) writeFileSync(join(webOut, `${name}.qml`), text);
writeFileSync(join(webOut, "qmldir"), ["module QtWebEngine", ...[...web].map(([name, { singleton }]) => `${singleton ? "singleton " : ""}${name} 1.0 ${name}.qml`), ""].join("\n"));
writeFileSync(join(webOut, "SOURCE"), `HAL-C2 ${pin}\napps/desktop-ljos/shell/ljostypes.json (QtWebEngine)\nGenerated by scripts/vendor-hal-c2.mjs: ljos-web has no QtWebEngine, so the\nbrowser panel compiles against these and shows a blank page.\n`);
writeFileSync(join(shellOut, "qmldir"), `${shellQmldir.join("\n")}\n`);
writeFileSync(
  join(shellOut, "SOURCE"),
  `${note("HalC2/Shell")}All but Shell.qml, Theme.qml and the scripts beside them, which are the site's.\n`,
);

// The MC's core node types (apps/server-ex/lib/hal_c2/flows/nodes/*.ex), as
// FlowsController lists them: each module's `spec(%{...})` read as data.
const nodesDir = "apps/server-ex/lib/hal_c2/flows/nodes";
const helpers = {
  input: (id, label, type, optional = false) => ({ id, label, type, optional }),
  output: (id, label, type) => ({ id, label, type }),
  setting: (key, label, type, extra = {}) => ({ key, label, type, ...extra }),
  spec: (fields) => ({ pluginId: null, inputs: [], outputs: [], config: [], permissions: [], ...fields }),
};
const nodeTypes = [];
for (const file of git("ls-tree", "--name-only", pin, `${nodesDir}/`).split("\n").filter((f) => f.endsWith(".ex"))) {
  const text = git("show", `${pin}:${file}`);
  for (const m of text.matchAll(/def spec do\n([\s\S]*?)\n  end\n/g)) {
    const js = m[1]
      .replace(/%\{/g, "{")
      .replace(/=>/g, ":")
      .replace(/\bnil\b/g, "null")
      .replace(/@\w+/g, "null")
      .replace(/\b[A-Z]\w*(?:\.\w+)+\([^)]*\)/g, "null");
    nodeTypes.push(new Function(...Object.keys(helpers), `return (${js});`)(...Object.values(helpers)));
  }
}
// The module is TypeScript (docs/DIALECT.md §5.1), which has no null: a
// field the MC leaves nil is left out, and so is a permission named by a
// module attribute, which reads as nil here.
const withoutNil = (v) =>
  Array.isArray(v)
    ? v.filter((x) => x !== null).map(withoutNil)
    : v !== null && typeof v === "object"
      ? Object.fromEntries(Object.entries(v).filter(([, x]) => x !== null).map(([k, x]) => [k, withoutNil(x)]))
      : v;
writeFileSync(join(shellOut, "nodeTypes.ts"), `// The MC's core node types at HAL-C2 ${pin.slice(0, 10)}, read from
// ${nodesDir}/ by scripts/vendor-hal-c2.mjs. Generated: do not edit.

// A socket a node takes a value at.
export interface Input {
    readonly id: string;
    readonly label: string;
    readonly type: string;
    readonly optional: boolean;
}
// A socket a node gives a value at.
export interface Output {
    readonly id: string;
    readonly label: string;
    readonly type: string;
}
// A setting of a node, as the inspector edits it.
export interface Setting {
    readonly key: string;
    readonly label: string;
    readonly type: string;
    readonly description?: string;
    readonly default?: string | number;
}
// A node type, as FlowsController lists it.
export interface NodeSpec {
    readonly type: string;
    readonly label: string;
    readonly description: string;
    readonly category: string;
    readonly role: string;
    readonly inputs: readonly Input[];
    readonly outputs: readonly Output[];
    readonly config: readonly Setting[];
    readonly permissions: readonly string[];
}

export const all: readonly NodeSpec[] = ${JSON.stringify(withoutNil(nodeTypes), null, 1)};
`);
console.log(`vendor-hal-c2: ${nodeTypes.length} node types: ${nodeTypes.map((t) => t.type).join(", ")}`);

// HAL-C2's standard palette, light and dark (packages/qml/themes.json), which
// the site's Theme stand-in hands the bricks: the shell in a window wears
// HAL-C2's own colours, not the site's.
const themes = JSON.parse(git("show", `${pin}:packages/qml/themes.json`));
writeFileSync(join(shellOut, "palette.ts"), `// HAL-C2's standard theme at ${pin.slice(0, 10)}, read from
// packages/qml/themes.json by scripts/vendor-hal-c2.mjs. Generated: do not edit.

// A palette: role to colour.
export type Palette = { readonly [role: string]: string };

export const light: Palette = ${JSON.stringify(themes.standard.light, null, 1)};
export const dark: Palette = ${JSON.stringify(themes.standard.dark, null, 1)};
// The corner radius the scale is drawn from.
export const radius: number = ${JSON.stringify(themes.radius)};
// The interface and code faces, as CSS-style lists.
export const fonts: { readonly ui: string; readonly mono: string } = ${JSON.stringify(themes.fonts, null, 1)};
`);

// Each example shell's own theme file (theme.json beside its shell.qml), as
// HAL-C2 loads it with the shell: the site's Theme reads it over the
// standard palette while that shell shows. One without a theme file (folders)
// wears the standard theme.
const shellThemes = Object.fromEntries(
  examples.filter((name) => exampleFiles.has(`${name}/theme.json`)).map((name) => [name, JSON.parse(exampleFiles.get(`${name}/theme.json`))]),
);
writeFileSync(join(shellOut, "shellThemes.ts"), `// HAL-C2's example shells' theme files at ${pin.slice(0, 10)}, read from
// ${examplesFrom}/*/theme.json by scripts/vendor-hal-c2.mjs. Generated: do not edit.

// A shell's theme file, as ThemeStore reads it.
export interface ShellTheme {
    readonly id: string;
    readonly name: string;
    readonly appearance: string;
    readonly colors: { readonly [role: string]: string };
    readonly window: { readonly opacity: number; readonly transparent: boolean; readonly blur: boolean; readonly frameless: boolean };
    readonly radius: string;
    readonly fonts: { readonly ui: string; readonly mono: string };
}

export const all: { readonly [shell: string]: ShellTheme } = ${JSON.stringify(shellThemes, null, 1)};
`);
