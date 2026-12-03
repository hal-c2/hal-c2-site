# hal-c2.ai

The website for [HAL-C2](https://github.com/hal-c2/hal-c2), built with
[ljos-web](https://github.com/hal-c2/ljos-web): a QML application that is
written to HTML at build time (every page, phone and desktop, light and
dark) and comes alive in the browser. Like HAL-C2 itself, the site has
swappable **shells**: the reader picks HAL-C2, Terminal, Glass or
Dashboard from the header and the same page is reframed and restyled.

## Build

```sh
mise run build     # -> dist/
mise run serve     # http://127.0.0.1:4533/
```

The build runs on ljos-web at the commit `ljos-web.sha` names.
`mise run build` first runs `mise run ljos-web`, which keeps a checkout
at that commit in `.ljos-web/` and builds it (qmlc, the compiler in the
page, the kernel, `pnpm install`). The first run clones (from
`~/dev/ljos-web` when it is a clone, whatever branch it is on, otherwise
GitHub; `LJOS_WEB_SOURCE` names another) and takes some minutes; after
that it is a moment. To build on another ljos-web on purpose, set
`LJOS_WEB_DIR`: the build then warns that it is not the pin instead of
refusing.

`LJOS_SITE_OUT` builds somewhere other than `dist/`. A build takes
about 15 s and fails on any QML error, with the file and line.

Screenshots at 1440×900 and 390×844 (and optionally one shell). The
page scrolls inside the app, not the document, so `STEPS=n` wheels down
a screen at a time and shoots each as `name-1.png`, `name-2.png`, …:

```sh
SCHEMES=dark,light SHELL_PICK=glass STEPS=2 \
  node scripts/shot.mjs http://127.0.0.1:4533 /tmp/shots / /shells/   # or: mise run shots -- /tmp/shots /
```

It prints the page's console errors and warnings under each file: there
should be none.

## Layout

| Path | What |
| --- | --- |
| `bundle/Main.qml` | The application: router, preferences, the page view and every `Contribution` the shells place. |
| `bundle/Shells/` | The site's shells: `Hal.qml` (the default, every page is prerendered in it), `Terminal.qml`, `Glass.qml`, `Dashboard.qml`. Each is a root `Rectangle` with `objectName: "<name>Shell"`, a `property var site` and `Slot { name: "site.…" }` items where the site's pieces go. |
| `bundle/Site/` | Pages (`Landing`, `ProvidersPage`, `ShellsPage`, `PluginsPage`, `FlowsPage`, `DownloadPage`) and the pieces they share (`Theme`, `Heading`, `Panel`, `FeatureCard`, `LinkButton`, `Rise`, `PageBase`, `Footer`). |
| `bundle/tokens.js` | Colour, type and shape tokens for each look (`hal`, `terminal`, `glass`, `dashboard`), light and dark. `Theme` reads the shown shell's. |
| `bundle/assets/` | Brand, fonts, provider logos (`harnesses/`), screenshots (`shots/`), the page head and `looks.css`. |
| `excerpts/` | Real source shown on the site: each file becomes `Excerpts.<camelName>` (see below). |
| `scripts/build.mjs` | The build: titles and descriptions per route, manifest, head, sitemap, 404. |

## Writing QML for this site

- **Colours, sizes, fonts come from `Theme`**, never literals: the page
  must look right in all four looks and both schemes, and it changes look
  live when the reader switches shell. Use `Theme.canvas`, `surface`,
  `surfaceRaised`, `border`, `divider`, `text`, `textMuted`, `accent`
  (blue), `accent2` (HAL amber in the HAL look), `accent3` (magenta in
  the HAL look), `glow`, `washStart`/`washEnd`, `codeBg`/`codeFg`; type
  steps `Theme.heroSize`…`captionSize` with their `…Line`; spacing
  `xxs 4, xs 8, s 12, m 16, l 24, xl 32, xxl 48, xxxl 64`; radii
  `radiusSmall/radius/radiusLarge`; fonts `Theme.display/sans/mono`.
  `Theme.brackets` is true in Terminal (square corner brackets, flat).
- **A page is a `PageBase`** (a `Column`) with `wide`, `room`, `inset`
  and `scroller`. Lay it out for both `wide` (≥1000 px) and narrow (390 px
  phone). Text wraps (`wrapMode: Text.WordWrap`, a `width`).
- **Below-the-fold sections go in `Rise { }`** so they ease in once.
- **A page reaches the site through `SiteState.site`**: `.router.go("/flows/")`,
  `.preferences.setShell("glass")` (`hal`, `terminal`, `glass`, `dashboard`),
  `.preferences.shell` (the one shown). It is null while a page is made
  alone, so guard it.
- **Words are translatable**: `t\`Like this\``.
- **Links**: `LinkButton { label; href; primary }` for calls to action;
  in-site routes are written as `"/shells/"`.
- **Code excerpts**: put the real file in `excerpts/` (e.g.
  `excerpts/glass-shell.qml`), then in QML `import "excerpts.js" as Excerpts`
  and show `Excerpts.glassShell.html` in a
  `Text { textFormat: Text.RichText; font.family: Theme.mono; font.pixelSize: Theme.codeSize; lineHeight: Theme.codeLine; lineHeightMode: Text.FixedHeight; color: Theme.codeFg }`
  on a `Theme.codeBg` panel. `.lines` and `.lang` are there too.
- **Never write a QML file's name whole inside a JS string** (`"X.qml"`):
  the web compiler turns it into an import. Lazy modules are listed in
  `Site/later.js` / `Shells/later.js`.
- **Keep the first load small**: no large images; heavy interactive parts
  go in their own QML file.
- Respect reduced motion: `Theme.calm` (animations off or fade-only).

## Deploy

GitHub Pages from `.github/workflows/site.yml`: a pull request builds,
a push to `main` builds and deploys. The workflow checks out
`hal-c2/ljos-web` at `ljos-web.sha` and builds it first. The build writes
`CNAME` (`hal-c2.ai`, from `LJOS_SITE_ORIGIN`). To move the site to a
newer ljos-web, change `ljos-web.sha` and check the build and shots.
