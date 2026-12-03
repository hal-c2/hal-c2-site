// hal-c2.ai as prerendered Ljós pages: the bundle (bundle/) is a Ljós
// application written in QML, compiled by ljos-web's site builder into
// a Solid app, and every route prerendered for a phone and a desktop,
// in light and dark. The shells the site swaps between are HAL-C2's
// own example shells, wearing their themes.
//
// ljos-web is not a package this repository installs: it is a checkout
// at the commit `ljos-web.sha` names, in .ljos-web (`mise run ljos-web`
// clones and builds it; `mise run build` runs that first), or wherever
// LJOS_WEB_DIR points. CI checks it out at the pin.
import { execSync } from "node:child_process";
import { createHash } from "node:crypto";
import { cpSync, existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { basename, dirname, extname, join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const here = resolve(dirname(fileURLToPath(import.meta.url)), "..");
// .ljos-web is the checkout `mise run ljos-web` keeps at the pin; LJOS_WEB_DIR
// names another.
const ljos = resolve(process.env.LJOS_WEB_DIR ?? join(here, ".ljos-web"));
const runtime = join(ljos, "packages/runtime");
if (!existsSync(join(runtime, "site.js"))) throw new Error(`hal-c2.ai: no ljos-web at ${ljos} (run \`mise run ljos-web\`, or set LJOS_WEB_DIR)`);
const { buildSite } = await import(pathToFileURL(join(runtime, "site.js")).href);
const { highlight } = await import(pathToFileURL(join(runtime, "markdown.js")).href);

// Where the site stands below its address's root: `/` at its own domain.
const base = process.env.LJOS_SITE_BASE ?? "/";
if (!base.startsWith("/") || !base.endsWith("/")) throw new Error(`hal-c2.ai: LJOS_SITE_BASE must start and end with /, not ${base}`);
// The site's canonical home: a page's canonical link, its og:url, the
// sitemap and robots.txt all name it.
const origin = process.env.LJOS_SITE_ORIGIN ?? "https://hal-c2.ai";

const bundle = join(here, "bundle");
const out = resolve(process.env.LJOS_SITE_OUT ?? join(here, "dist"));
const qmlc = process.env.QMLC ?? join(ljos, "target/debug/qmlc");
if (!existsSync(qmlc)) throw new Error(`hal-c2.ai: no qmlc at ${qmlc} (cargo build -p qmlc in ${ljos}, or set QMLC)`);

// ---------------------------------------------------------------------
// The pages, each with the title and description a search result and a
// shared link show.
const after = " — HAL-C2";
const pages = [
  {
    route: "/",
    title: "HAL-C2 — the control plane for coding agents",
    description: "HAL-C2 is an open-source control plane for coding agents on your own machines: every provider you already pay for in one place, a desktop shell you can rewrite live, plugins, and flows with a node editor.",
  },
  {
    route: "/providers/",
    title: `Providers${after}`,
    description: "Claude Code, Codex, Cursor, Grok Build, OpenCode, Antigravity, Pi and any ACP Registry agent: pick per thread, switch mid-thread with a handoff, and delegate across providers.",
  },
  {
    route: "/shells/",
    title: `Shells${after}`,
    description: "HAL-C2's whole window is a QML file you own. Swap the layout and theme live, start from a terminal, glass or dashboard example, and a broken edit never locks you out.",
  },
  {
    route: "/plugins/",
    title: `Plugins${after}`,
    description: "Extend HAL-C2 from a one-file QML widget up to server plugins that add pages, agent tools and flow nodes, each permission granted by you.",
  },
  {
    route: "/flows/",
    title: `Flows${after}`,
    description: "Flows are graphs of typed nodes that run on your machine: triggers, agents, state and effects, now with a Blender-style canvas node editor.",
  },
  {
    route: "/download/",
    title: `Download${after}`,
    description: "Get HAL-C2: the MC server for macOS (Apple Silicon) and Linux, and desktop, terminal and phone clients built from source. Open source and early.",
  },
];

// ---------------------------------------------------------------------
// Code the pages quote (excerpts/), highlighted here so a page carries
// coloured code and no highlighter: each file becomes one entry of
// bundle/Site/excerpts.ts, named by its file in camelCase
// (terminal-status.qml -> terminalStatus), with `code` (the text) and
// `html` (rich text a Text shows as is: `tok-*` spans the head colours,
// spaces kept, lines broken). A lazy page imports it, so only that
// page's module carries it. Generated each build; do not edit by hand.
const excerptsDir = join(here, "excerpts");
const langOf = { ".qml": "qml", ".js": "js", ".mjs": "js", ".ts": "ts", ".json": "json", ".sh": "sh", ".toml": "toml" };
const camel = (name) => name.replace(/[-_. ]+([a-zA-Z0-9])/g, (_, letter) => letter.toUpperCase());
const shownAs = (html) =>
  html
    .replace(/\n$/, "")
    .split("\n")
    .map((line) => line.replace(/(^|>)([^<]+)/g, (_, before, words) => before + words.replace(/ /g, "&nbsp;")))
    .join("<br/>");
{
  const entries = existsSync(excerptsDir)
    ? readdirSync(excerptsDir)
        .filter((name) => langOf[extname(name)])
        .sort()
        .map((name) => {
          const code = readFileSync(join(excerptsDir, name), "utf8").replace(/\s+$/, "");
          const lang = langOf[extname(name)];
          return [camel(basename(name, extname(name))), { file: name, lang, lines: code.split("\n").length, code, html: shownAs(highlight(code, lang)) }];
        })
    : [];
  writeFileSync(
    join(bundle, "Site/excerpts.ts"),
    `// Generated by scripts/build.mjs from excerpts/: the code the pages
// quote, coloured. Do not edit by hand.

// A quoted file: its name, its language, how many lines it has, its
// text, and the text as rich text.
export interface Excerpt {
    readonly file: string;
    readonly lang: string;
    readonly lines: number;
    readonly code: string;
    readonly html: string;
}
${entries.map(([name, value]) => `export const ${name}: Excerpt = ${JSON.stringify(value)};`).join("\n")}
`,
  );
}

// ---------------------------------------------------------------------
// The bundle's manifest, of the bundle as it stands now.
function files(directory, prefix = "") {
  return readdirSync(directory, { withFileTypes: true }).flatMap((entry) =>
    entry.isDirectory() ? files(join(directory, entry.name), `${prefix}${entry.name}/`) : [`${prefix}${entry.name}`],
  );
}
const ownModules = ["Site", "Shells", "HalC2.Shell", "HalC2.Bricks"];
const paths = files(bundle).filter((path) => path !== "ljos-site.json").sort();
const imports = new Set();
for (const path of paths.filter((path) => path.endsWith(".qml"))) {
  for (const [, uri] of readFileSync(join(bundle, path), "utf8").matchAll(/^\s*import\s+([A-Za-z_][\w.]*)/gm)) {
    if (!ownModules.includes(uri)) imports.add(uri);
  }
}
let ljosWeb = "0".repeat(40);
try {
  ljosWeb = execSync("git rev-parse HEAD", { cwd: ljos, encoding: "utf8" }).trim();
} catch { /* a tarball: no commit to name */ }
const pinned = existsSync(join(here, "ljos-web.sha")) ? readFileSync(join(here, "ljos-web.sha"), "utf8").trim() : "";
// Another commit of ljos-web can fail in ways that have nothing to do with
// the site, so it is refused unless LJOS_WEB_DIR names it on purpose.
if (pinned && pinned !== ljosWeb) {
  const said = `hal-c2.ai: ljos-web at ${ljos} is at ${ljosWeb.slice(0, 10)}, but ljos-web.sha pins ${pinned.slice(0, 10)}`;
  if (!process.env.LJOS_WEB_DIR) throw new Error(`${said} (run \`mise run ljos-web\`)`);
  console.warn(`${said}: building with it, as LJOS_WEB_DIR asks`);
}
writeFileSync(
  join(bundle, "ljos-site.json"),
  `${JSON.stringify(
    {
      format: "ljos-site",
      version: 1,
      target: "web",
      entry: "Main.qml",
      blocks: [
        { block: "Site.Router", file: "Site/Router.qml" },
        { block: "Site.Preferences", file: "Site/Preferences.qml" },
      ],
      files: paths.map((path) => ({ path, bytes: statSync(join(bundle, path)).size })),
      left_out: [],
      modules: ownModules.map((module) => ({ module, qmldir: `${module.replaceAll(".", "/")}/qmldir` })),
      imports: [...imports].sort(),
      ljos_web: ljosWeb,
    },
    null,
    2,
  )}\n`,
);

// ---------------------------------------------------------------------
// bundle/tokens.js's two tones and each look's, the table Site/Theme.qml reads.
function tones() {
  const source = readFileSync(join(bundle, "tokens.js"), "utf8").replace(/^\.pragma library$/m, "");
  return new Function(`${source}\nreturn { light, dark, looks };`)();
}

// The other shells' colours, which siteHead() names and the build
// writes beside the pages.
let looksSheet;

// The site's head, with the colours of bundle/tokens.js written in as
// CSS custom properties: one table, so the HTML around the app and the
// app never disagree.
function siteHead() {
  const { light, dark, looks } = tones();
  const css = (name) => `--ljos-${name.replace(/[A-Z]/g, (letter) => `-${letter.toLowerCase()}`)}`;
  // A colour with alpha is written as QML reads it, #AARRGGBB; CSS
  // reads eight digits as #RRGGBBAA, so it is turned round for the head.
  const color = (value) => (/^#[0-9a-f]{8}$/i.test(value) ? `#${value.slice(3)}${value.slice(1, 3)}` : value);
  const declarations = (tone) =>
    [
      ...Object.entries(tone)
        .filter(([, value]) => typeof value === "string")
        .map(([name, value]) => `${css(name)}: ${color(value)};`),
      `--ljos-codeblock-border: ${tone.divider};`,
      `--ljos-codeblock-focus: ${tone.focus};`,
      ...Object.entries(tone.code).map(([tag, value]) => `--ljos-code-${tag}: ${color(value)};`),
    ].join(" ");
  const shape = (look) =>
    [
      `--ljos-font-display: ${look.fonts.display};`,
      `--ljos-font-sans: ${look.fonts.sans};`,
      `--ljos-font-mono: ${look.fonts.mono};`,
      `--ljos-radius-small: ${look.shape.radiusSmall}px;`,
      `--ljos-radius: ${look.shape.radius}px;`,
      `--ljos-radius-large: ${look.shape.radiusLarge}px;`,
    ].join(" ");
  // Every page is written in the HAL shell (tokens.js's own light and
  // dark), so its colours alone are in the head and decide the first
  // paint. Each other shell's are under the name of the shell shown,
  // in a stylesheet of their own the page asks for once a reader keeps
  // or shows another shell (shells.js `dress`).
  const scoped = (shell, tail = "", scheme = "") =>
    `:root${scheme}[data-ljos-shell="${shell}"]:not([data-ljos-shell-showing])${tail}, :root${scheme}[data-ljos-shell-showing="${shell}"]${tail}`;
  const tokens = [
    `  :root { ${declarations(light)} ${shape(looks.hal)} }`,
    `  @media (prefers-color-scheme: dark) { :root:not([data-ljos-scheme="light"]) { ${declarations(dark)} } }`,
    `  :root[data-ljos-scheme="dark"] { ${declarations(dark)} }`,
  ].join("\n");
  const others = Object.entries(looks)
    .filter(([shell]) => shell !== "hal")
    .flatMap(([shell, look]) => [
      `${scoped(shell)} { ${declarations(look.light)} ${shape(look)} }`,
      `@media (prefers-color-scheme: dark) { ${scoped(shell, ':not([data-ljos-scheme="light"])')} { ${declarations(look.dark)} } }`,
      `${scoped(shell, "", '[data-ljos-scheme="dark"]')} { ${declarations(look.dark)} }`,
    ])
    .join("\n");
  // And what a shell does beyond its colours, as Terminal's scan.
  const ways = readFileSync(join(bundle, "assets/looks.css"), "utf8").replace(/^[ \t]*\/\*[\s\S]*?\*\/\n/gm, "");
  const sheet = `${others}\n${ways}`;
  looksSheet = { name: `looks-${createHash("sha256").update(sheet).digest("hex").slice(0, 10)}.css`, text: sheet };
  // The site's own faces (bundle/assets/fonts, served at the base's
  // fonts/): DM Sans is fetched with the page, so its first lines are
  // set in it; JetBrains Mono comes when code or the terminal shows.
  const faces = [
    { family: "DM Sans", file: "dm-sans-latin.woff2", weight: "100 1000", style: "normal", early: true },
    { family: "JetBrains Mono", file: "jetbrains-mono-latin.woff2", weight: "100 800", style: "normal" },
  ];
  const latin = "U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2190-2199, U+2212, U+2215, U+FEFF, U+FFFD";
  const fontFaces = faces
    .map((face) => `  @font-face { font-family: "${face.family}"; src: url("${base}fonts/${face.file}") format("woff2"); font-weight: ${face.weight}; font-style: ${face.style}; font-display: swap; unicode-range: ${latin}; }`)
    .join("\n");
  const preloads = faces
    .filter((face) => face.early)
    .map((face) => `<link rel="preload" href="${base}fonts/${face.file}" as="font" type="font/woff2" crossorigin />`)
    .join("\n");
  // Where the app keeps the reader's scheme and shell, read from the
  // scripts that keep them, so the head never disagrees with them.
  const scheme = readFileSync(join(bundle, "scheme.js"), "utf8").replace(/^\.pragma library$/m, "");
  const { key } = new Function(`${scheme}\nreturn { key };`)();
  const shells = readFileSync(join(bundle, "shells.js"), "utf8").replace(/^\.(pragma library|import .*)$/gm, "");
  const shellKey = new Function(`${shells}\nreturn key;`)();
  // How long the head waits for a kept shell before it shows the page
  // anyway: its fade's delay and its script's timer, one number.
  const shellWait = 2500;
  return readFileSync(join(bundle, "assets/head.html"), "utf8")
    .replace(/^[ \t]*(?:<!--[\s\S]*?-->|\/\*[\s\S]*?\*\/)\n/gm, "")
    .replace("%SCHEME_KEY%", () => JSON.stringify(key))
    .replace("%SHELL_KEY%", () => JSON.stringify(shellKey))
    .replaceAll("%SHELL_WAIT%", () => String(shellWait))
    .replace("%LJOS_TOKENS%", () => tokens)
    .replace("%LOOKS_CSS%", () => `${base}${looksSheet.name}`)
    .replace("%FONT_FACES%", () => fontFaces)
    .replace("%FONT_PRELOADS%", () => preloads)
    .replaceAll("%LIGHT_CANVAS%", light.canvas)
    .replaceAll("%DARK_CANVAS%", dark.canvas);
}

// ---------------------------------------------------------------------
// Built as a machine with no Qt 6 builds it, as CI does: the site is a
// Ljós application whose controls are Ljós's own, and a Qt that happens
// to be installed must not decide which QML the build bundles. The
// scrub is the build's alone; the caller's environment is put back.
const saved = { PATH: process.env.PATH, QT_INSTALL_QML: process.env.QT_INSTALL_QML, QML_IMPORT_PATH: process.env.QML_IMPORT_PATH };
const noQt = mkdtempSync(join(process.env.TMPDIR ?? tmpdir(), "hal-c2-site-no-qt-"));
let built;
const timings = {};
try {
  process.env.PATH = noQt;
  delete process.env.QT_INSTALL_QML;
  delete process.env.QML_IMPORT_PATH;
  rmSync(out, { recursive: true, force: true });
  built = await buildSite({
    dir: bundle,
    out,
    qmlc,
    qt: [],
    head: siteHead(),
    timings,
    prerender: {
      sizes: [
        { width: 390, height: 844 },
        { width: 1440, height: 900, from: 1000 },
      ],
      schemes: ["light", "dark"],
      pages: pages.map(({ route, title, description }) => ({ route, title, description, props: { route } })),
    },
  });
} finally {
  for (const [name, value] of Object.entries(saved)) {
    if (value === undefined) delete process.env[name];
    else process.env[name] = value;
  }
  rmSync(noQt, { recursive: true, force: true });
}

writeFileSync(join(out, looksSheet.name), looksSheet.text);

// Each page is told the base it stands at, in its head, before
// anything of the page runs.
const htmlUnder = (directory) =>
  readdirSync(directory, { withFileTypes: true }).flatMap((entry) =>
    entry.isDirectory() ? htmlUnder(join(directory, entry.name)) : entry.name.endsWith(".html") ? [join(directory, entry.name)] : [],
  );
for (const file of htmlUnder(out)) {
  const html = readFileSync(file, "utf8");
  const at = html.indexOf("<head>");
  if (at < 0) throw new Error(`hal-c2.ai: ${file} has no <head> to name the base in`);
  writeFileSync(file, `${html.slice(0, at + 6)}\n    <meta name="ljos-base" content="${base}">${html.slice(at + 6)}`);
}

// Each page's address on the site's home: in its head, and in the
// sitemap robots.txt names. Its icons are named in its head too.
const icons = `<link rel="icon" href="${base}favicon.svg" type="image/svg+xml">\n    <link rel="icon" href="${base}favicon.ico" sizes="32x32">\n    <link rel="apple-touch-icon" href="${base}apple-touch-icon.png">`;
const escapeXml = (text) => text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&apos;");
const addressOf = (route) => `${origin}${route}`;
for (const { route } of pages) {
  const file = join(out, route.slice(1), "index.html");
  const html = readFileSync(file, "utf8");
  const at = html.indexOf("</head>");
  if (at < 0) throw new Error(`hal-c2.ai: ${file} has no </head> to name its address in`);
  const address = escapeXml(addressOf(route));
  writeFileSync(file, `${html.slice(0, at)}  ${icons}\n    <link rel="canonical" href="${address}">\n    <meta property="og:url" content="${address}">\n  ${html.slice(at)}`);
}
writeFileSync(
  join(out, "sitemap.xml"),
  `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${pages.map(({ route }) => `  <url><loc>${escapeXml(addressOf(route))}</loc></url>\n`).join("")}</urlset>\n`,
);
writeFileSync(join(out, "robots.txt"), `User-agent: *\nAllow: /\n\nSitemap: ${origin}/sitemap.xml\n`);

// The page for an address the site has no page for: plain HTML, no
// script, every address in it from the base (Pages serves it at any
// depth), in the HAL shell's own colours.
{
  const { light, dark } = tones();
  const notFound = `<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="ljos-base" content="${base}">
    <meta name="robots" content="noindex">
    <meta name="description" content="There is no page at this address on hal-c2.ai.">
    <title>Page not found${after}</title>
    ${icons}
    <style>
      @font-face { font-family: "DM Sans"; src: url("${base}fonts/dm-sans-latin.woff2") format("woff2"); font-weight: 100 1000; font-display: swap; }
      :root { color-scheme: light dark; --bg: ${light.canvas}; --panel: ${light.surface}; --ink: ${light.text}; --muted: ${light.textMuted}; --accent: ${light.accent}; --border: ${light.divider}; --on-accent: ${light.textOnAccent}; }
      @media (prefers-color-scheme: dark) { :root { --bg: ${dark.canvas}; --panel: ${dark.surface}; --ink: ${dark.text}; --muted: ${dark.textMuted}; --accent: ${dark.accent}; --border: ${dark.divider}; --on-accent: ${dark.textOnAccent}; } }
      html, body { margin: 0; background: var(--bg); color: var(--ink); font-family: "DM Sans", system-ui, sans-serif; }
      body { min-height: 100vh; display: flex; flex-direction: column; }
      header { display: flex; align-items: center; flex-wrap: wrap; gap: 8px 28px; padding: 12px 20px; border-bottom: 1px solid var(--border); }
      header .home { display: flex; align-items: center; gap: 10px; }
      .light { display: none; }
      @media (prefers-color-scheme: light) { .dark { display: none; } .light { display: inline; } }
      nav { display: flex; flex-wrap: wrap; gap: 8px 22px; }
      nav a { color: var(--ink); text-decoration: none; font-size: 15px; }
      a:hover { text-decoration: underline; }
      a:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; border-radius: 4px; }
      main { flex: 1; width: min(680px, calc(100% - 40px)); margin: 0 auto; padding: 64px 0; }
      h1 { font-size: 40px; font-weight: 600; letter-spacing: -0.02em; margin: 0 0 12px; }
      p { font-size: 17px; line-height: 1.55; color: var(--muted); margin: 0 0 28px; }
      main .go { display: inline-block; padding: 11px 18px; border-radius: 999px; background: var(--accent); color: var(--on-accent); font-weight: 600; font-size: 15px; text-decoration: none; }
      main .more { margin-left: 16px; color: var(--accent); font-size: 15px; }
      footer { padding: 14px 20px; border-top: 1px solid var(--border); background: var(--panel); color: var(--muted); font-size: 13px; text-align: center; }
      footer a { color: var(--ink); text-decoration: none; }
    </style>
  </head>
  <body>
    <header>
      <a class="home" href="${base}" aria-label="HAL-C2, home"><img src="${base}brand/hal-c2-avatar.svg" width="34" height="30" alt=""><img class="dark" src="${base}brand/hal-c2-logotype.svg" height="16" alt=""><img class="light" src="${base}brand/hal-c2-logotype-light.svg" height="16" alt=""></a>
      <nav aria-label="Site">
        <a href="${base}providers/">Providers</a>
        <a href="${base}shells/">Shells</a>
        <a href="${base}plugins/">Plugins</a>
        <a href="${base}flows/">Flows</a>
        <a href="${base}download/">Download</a>
      </nav>
    </header>
    <main>
      <h1>Page not found</h1>
      <p>There is no page at this address. It may have moved, or the link that brought you here may be mistyped.</p>
      <a class="go" href="${base}">Go to the front page</a><a class="more" href="${base}download/">Download HAL-C2</a>
    </main>
    <footer>The open-source control plane for coding agents · <a href="https://github.com/hal-c2/hal-c2">GitHub</a></footer>
  </body>
</html>
`;
  writeFileSync(join(out, "404.html"), notFound);
}

// What the pages name from the site's root.
{
  const assets = join(bundle, "assets");
  cpSync(join(assets, "brand/hal-c2-avatar.svg"), join(out, "favicon.svg"));
  for (const name of ["apple-touch-icon.png", "favicon.ico", "og-image.png"]) if (existsSync(join(assets, name))) cpSync(join(assets, name), join(out, name));
  for (const dir of ["fonts", "brand", "harnesses", "shots"]) if (existsSync(join(assets, dir))) cpSync(join(assets, dir), join(out, dir), { recursive: true });
  // The header's GitHub mark, in each look's text colour for each scheme (Site/GitHubMark.qml).
  mkdirSync(join(out, "pictures"), { recursive: true });
  const githubMark = readFileSync(join(assets, "github-mark.svg"), "utf8");
  for (const [look, toned] of Object.entries(tones().looks)) {
    const name = look === "hal" ? "github-mark" : `github-mark-${look}`;
    writeFileSync(join(out, "pictures", `${name}.svg`), githubMark.replace("%TEXT%", () => toned.light.text));
    writeFileSync(join(out, "pictures", `${name}-dark.svg`), githubMark.replace("%TEXT%", () => toned.dark.text));
  }
  // The domain GitHub Pages serves the site at.
  if (base === "/" && origin.startsWith("https://")) writeFileSync(join(out, "CNAME"), `${new URL(origin).host}\n`);
}

console.log(`hal-c2.ai: ${pages.length} pages, standing at ${base}, into ${out} (${built.files?.length ?? "?"} files, ${built.bytes ?? "?"} bytes)`);
if (Object.keys(timings).length) console.log(`hal-c2.ai: ${JSON.stringify(timings)}`);
