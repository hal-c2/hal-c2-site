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
const roots = ["NodeEditor", "NodeInspector"];

const git = (...args) => execFileSync("git", ["-C", repo, ...args], { encoding: "utf8", maxBuffer: 64 << 20 });
const listed = new Set(git("ls-tree", "-r", "--name-only", pin, from).split("\n").filter(Boolean).map((p) => p.slice(from.length + 1)));
const show = (path) => git("show", `${pin}:${from}/${path}`);

const files = new Map();
const queue = roots.map((r) => `${r}.qml`);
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
}

rmSync(out, { recursive: true, force: true });
for (const [path, text] of files) {
  mkdirSync(dirname(join(out, path)), { recursive: true });
  writeFileSync(join(out, path), text);
}
const types = [...files.keys()].filter((p) => p.endsWith(".qml") && !p.includes("/")).map((p) => p.slice(0, -4)).sort();
writeFileSync(join(out, "qmldir"), [`module HalC2.Bricks`, ...types.map((t) => `${t} 1.0 ${t}.qml`), ""].join("\n"));
writeFileSync(join(out, "SOURCE"), `HAL-C2 ${pin}\n${from}\nCopied by scripts/vendor-hal-c2.mjs; change them in HAL-C2, not here.\n`);
console.log(`vendor-hal-c2: ${files.size} files from ${pin.slice(0, 10)}:\n  ${[...files.keys()].sort().join("\n  ")}`);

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
const shellOut = join(here, "bundle/HalC2/Shell");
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
