// `mise run ljos-web`: a checkout of ljos-web at the commit ljos-web.sha
// pins, in .ljos-web/, built for the site (qmlc, the compiler in the page,
// the kernel, the JavaScript packages). `mise run build` runs it first, so
// the build never reads a checkout at some other commit.
//
// It clones from LJOS_WEB_SOURCE: by default ~/dev/ljos-web where that is a
// clone (whatever branch it is on: only its objects are read), otherwise
// GitHub. A checkout already at the pin and built is left as it is, so after
// the first run this takes a moment. LJOS_WEB_DIR, when set, is used as it
// is and nothing is cloned or built.
import { execFileSync } from "node:child_process";
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const here = resolve(dirname(fileURLToPath(import.meta.url)), "..");
if (process.env.LJOS_WEB_DIR) {
  console.log(`ljos-web: LJOS_WEB_DIR is set (${process.env.LJOS_WEB_DIR}); using it as it is`);
  process.exit(0);
}
const pin = readFileSync(join(here, "ljos-web.sha"), "utf8").trim();
const dir = join(here, ".ljos-web");
const stamp = join(dir, ".hal-c2-site-built");
const local = join(process.env.HOME ?? "", "dev/ljos-web");
const source = process.env.LJOS_WEB_SOURCE ?? (existsSync(join(local, ".git")) ? local : "https://github.com/hal-c2/ljos-web");

const run = (cmd, args, cwd = dir) => {
  console.log(`ljos-web: ${cmd} ${args.join(" ")}`);
  execFileSync(cmd, args, { cwd, stdio: "inherit" });
};
const git = (...args) => execFileSync("git", ["-C", dir, ...args], { encoding: "utf8" }).trim();
const has = (sha) => {
  try { git("cat-file", "-e", `${sha}^{commit}`); return true; } catch { return false; }
};

if (!existsSync(join(dir, ".git"))) run("git", ["clone", "--no-checkout", source, dir], here);
if (!has(pin)) {
  run("git", ["fetch", "origin"]);
  if (!has(pin) && source !== "https://github.com/hal-c2/ljos-web") run("git", ["fetch", "https://github.com/hal-c2/ljos-web", pin]);
}
if (git("rev-parse", "HEAD") !== pin) run("git", ["checkout", "--detach", pin]);

const built = existsSync(stamp) ? readFileSync(stamp, "utf8").trim() : "";
if (built === pin && existsSync(join(dir, "target/debug/qmlc"))) {
  console.log(`ljos-web: .ljos-web is at ${pin.slice(0, 10)} and built`);
  process.exit(0);
}
// ljos-web's own tools (its mise.toml), so its tasks build with its pinned
// Rust and Node.
run("mise", ["trust", join(dir, "mise.toml")]);
run("mise", ["install"]);
run("mise", ["exec", "--", "cargo", "build", "--bin", "qmlc", "--locked"]);
run("mise", ["run", "build:wasm-compiler"]);
run("mise", ["run", "build:kernel"]);
run("mise", ["exec", "--", "pnpm", "install", "--frozen-lockfile"]);
writeFileSync(stamp, `${pin}\n`);
console.log(`ljos-web: .ljos-web is at ${pin.slice(0, 10)} and built`);
