import { join } from "node:path";
import { createRequire } from "node:module";
const require = createRequire(join(process.env.LJOS_WEB_DIR ?? join(import.meta.dirname, "../.ljos-web"), "packages/runtime/package.json"));
const { chromium } = require("@playwright/test");
const [,, base, outDir, ...routes] = process.argv;
const browser = await chromium.launch();
const sizes = [{ name: "desk", width: 1440, height: 900 }, { name: "phone", width: 390, height: 844 }];
const schemes = (process.env.SCHEMES ?? "dark,light").split(",");
const shell = process.env.SHELL_PICK;
for (const scheme of schemes) for (const s of sizes) for (const r of routes) {
  const ctx = await browser.newContext({ viewport: { width: s.width, height: s.height }, colorScheme: scheme, deviceScaleFactor: 1 });
  const page = await ctx.newPage();
  const errs = [];
  page.on("pageerror", (e) => errs.push("pageerror: " + e.message));
  page.on("console", (m) => { if (m.type() === "error" || m.type() === "warning") errs.push(m.type() + ": " + m.text()); });
  if (shell) await ctx.addInitScript((sh) => { try { localStorage.setItem("hal-c2.ai:shell", sh); } catch {} }, shell);
  await page.goto(base + r, { waitUntil: "networkidle" });
  await page.waitForTimeout(Number(process.env.WAIT ?? 2500));
  const name = `${outDir}/${(r.replaceAll("/", "_") || "_")}${shell ? "-" + shell : ""}-${s.name}-${scheme}.png`;
  await page.screenshot({ path: name, fullPage: process.env.FULL === "1" });
  // The page scrolls inside the app, not the document: STEPS=n wheels down a
  // screen at a time and shoots each, as name-1.png, name-2.png, ...
  const steps = Number(process.env.STEPS ?? 0);
  await page.mouse.move(s.width / 2, s.height / 2);
  for (let i = 1; i <= steps; i++) {
    await page.mouse.wheel(0, s.height - 120);
    await page.waitForTimeout(900);
    await page.screenshot({ path: name.replace(/\.png$/, `-${i}.png`) });
  }
  console.log(name, errs.length ? "\n  " + errs.slice(0, 8).join("\n  ") : "");
  await ctx.close();
}
await browser.close();
