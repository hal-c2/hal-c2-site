// Every page of the built site, run in a browser: each route at a desk's
// width and a phone's, dark and light, and on the pages with HAL-C2 in a
// window, each of its shells in turn. Any error the page throws, and any
// error or warning it writes to the console, fails the check, as ljos-web's
// own tests fail on them. The build alone cannot tell: a page is written
// to HTML when it is built, and only throws once it runs.
//
// `node scripts/check.mjs [dist] [port]`: serves the folder (dist/ when
// unset) at the port (4620 when unset) while it runs, at the base the build
// was told (LJOS_SITE_BASE, `/` when unset). Playwright and its Chromium are
// ljos-web's (LJOS_WEB_DIR, or .ljos-web/); `mise run check` installs that
// Chromium first.
import { spawn } from "node:child_process";
import { readdirSync, statSync } from "node:fs";
import { createRequire } from "node:module";
import { join, relative, resolve } from "node:path";

const here = resolve(import.meta.dirname, "..");
const dist = resolve(process.argv[2] ?? join(here, "dist"));
const port = Number(process.argv[3] ?? 4620);
const siteBase = process.env.LJOS_SITE_BASE ?? "/";
if (!siteBase.startsWith("/") || !siteBase.endsWith("/")) throw new Error(`check: LJOS_SITE_BASE must start and end with /, not ${siteBase}`);
const ljos = resolve(process.env.LJOS_WEB_DIR ?? join(here, ".ljos-web"));
const { chromium } = createRequire(join(ljos, "packages/runtime/package.json"))("@playwright/test");

// The routes are the folders the build wrote a page into.
function routes(dir) {
  const found = [];
  for (const name of readdirSync(dir)) {
    const path = join(dir, name);
    if (name === "index.html") found.push(relative(dist, dir) ? `/${relative(dist, dir)}/` : "/");
    else if (statSync(path).isDirectory()) found.push(...routes(path));
  }
  return found.sort();
}

// The pages that run HAL-C2 in a window, and the shells it can run there
// (bundle/Site/ShellPreview.qml names them).
const WINDOWED = ["/", "/shells/"];
const SHELLS = ["Minimal", "Dashboard", "Glass", "Terminal", "Folders", "Default"];
const SIZES = [
  { name: "desk", width: 1440, height: 900 },
  { name: "phone", width: 390, height: 844 },
];
const SETTLE = 1500;
// How long a page may take to be taken over: hal-c2.ai's home is about
// 5.5 s on a desktop (hal-c2/hal-c2-site#3), CI's runner slower.
const HYDRATED = 30000;

// What the pages are known to say, each with the issue it is fixed under:
// told, and no failure. Anything else fails, and so does an entry here that
// no page says any longer, so that the list cannot outlive its issue.
const KNOWN = [
  { said: /^warning: ljos-web: RowLayout is laid out again each time it is laid out/, issue: "https://github.com/hal-c2/hal-c2-site/issues/3" },
  { said: /^warning: ljos-web: hydration mismatch: the page asks for an element for Text where the prerendered page has one for AbstractButton/, issue: "https://github.com/hal-c2/hal-c2-site/issues/3" },
];

// The check's own server, or none: a port something else already holds
// would have the check run whatever that serves.
const origin = `http://127.0.0.1:${port}`;
if (await fetch(origin).then(() => true, () => false)) throw new Error(`check: something already answers at ${origin}; name another port`);
const problems = [];
const known = new Map(KNOWN.map((entry) => [entry, 0]));
// What a page said: known, or a problem.
function said(where, what) {
  const entry = KNOWN.find(({ said }) => said.test(what));
  if (entry) known.set(entry, known.get(entry) + 1);
  else problems.push(`${where}: ${what}`);
}
// From here on the server is stopped however the check ends, so that no
// server of a failed check is left holding the port.
const server = spawn(process.execPath, [join(here, "scripts/serve.mjs"), dist, String(port), siteBase], { stdio: "ignore" });
let ended = null;
server.on("exit", (code) => (ended = code));
let browser;
try {
  for (let tries = 0; ; tries++) {
    if (ended !== null) throw new Error(`check: the server for ${dist} stopped (${ended})`);
    try {
      await fetch(origin + siteBase);
      break;
    } catch (error) {
      if (tries > 50) throw error;
      await new Promise((done) => setTimeout(done, 100));
    }
  }
  browser = await chromium.launch();
  for (const route of routes(dist)) {
    for (const size of SIZES) {
      for (const scheme of ["dark", "light"]) {
        const where = `${route} (${size.name}, ${scheme})`;
        const context = await browser.newContext({ viewport: size, colorScheme: scheme });
        const page = await context.newPage();
        let doing = "loading";
        page.on("pageerror", (error) => said(`${where}, ${doing}`, `error: ${error.message}`));
        page.on("console", (message) => {
          if (message.type() === "error" || message.type() === "warning") said(`${where}, ${doing}`, `${message.type()}: ${message.text()}`);
        });
        const response = await page.goto(origin + siteBase + route.slice(1), { waitUntil: "networkidle" });
        if (!response?.ok()) problems.push(`${where}: answered ${response?.status()}`);
        // The prerendered page is the page's once ljos-web has taken it over.
        doing = "hydrating";
        const hydrated = await page
          .waitForSelector("[data-ljos-hydrated]", { state: "attached", timeout: HYDRATED })
          .then(() => true, () => false);
        if (!hydrated) problems.push(`${where}: not hydrated within ${HYDRATED} ms`);
        await page.waitForTimeout(SETTLE);
        if (WINDOWED.includes(route)) {
          for (const shell of SHELLS) {
            doing = `running the ${shell} shell`;
            const chip = page.getByRole("radio", { name: shell, exact: true });
            if ((await chip.count()) !== 1) {
              problems.push(`${where}: no one choice of the ${shell} shell`);
              continue;
            }
            await chip.scrollIntoViewIfNeeded();
            await chip.click();
            await page.waitForTimeout(SETTLE);
          }
        }
        console.log(`${where}: ${problems.filter((problem) => problem.startsWith(where)).length ? "problems" : "ok"}`);
        await context.close();
      }
    }
  }
} finally {
  try {
    await browser?.close();
  } finally {
    server.kill();
  }
}

for (const [entry, times] of known) {
  if (times) console.log(`known, ${times} time(s): ${entry.said.source} (${entry.issue})`);
  else problems.push(`no page says ${entry.said.source} any longer: take it out of KNOWN (${entry.issue})`);
}

if (problems.length) {
  console.error(`\n${problems.length} problem(s):\n${problems.map((problem) => `  ${problem}`).join("\n")}`);
  process.exit(1);
}
console.log(`\nEvery page ran without an error or a warning${[...known.values()].some(Boolean) ? " beyond the known ones above" : ""}.`);
