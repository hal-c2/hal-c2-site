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
| `bundle/Shells/` | The site's shells: `Hal.qml` (the default, every page is prerendered in it), `Terminal.qml`, `Glass.qml`, `Dashboard.qml`. Each is a root `Rectangle` with `objectName: "<name>Shell"`, a `property S.Site site` (`site.ts`) and `Slot { name: "site.…" }` items where the site's pieces go. |
| `bundle/HalC2/Bricks/` | HAL-C2's own QML (the node editor, its inspector and add menu, and what they use), copied at `hal-c2.sha` by `mise run vendor-hal-c2`. Do not edit: change it in HAL-C2 and copy it again. |
| `bundle/HalC2/Shell/` | The site's stand-in for HAL-C2's `Shell` and `Theme` singletons: `flows.ts` does what the MC does to one flow held in the page, `Theme` maps HAL-C2's colour roles onto the site's `Theme`. `nodeTypes.ts` is generated with the bricks; `clock.js` is the time now. |
| `bundle/Site/` | Pages (`Landing`, `ProvidersPage`, `ShellsPage`, `PluginsPage`, `FlowsPage`, `DownloadPage`) and the pieces they share (`Theme`, `Heading`, `Panel`, `FeatureCard`, `LinkButton`, `Rise`, `PageBase`, `Footer`). |
| `bundle/tokens.js` | Colour, type and shape tokens for each look (`hal`, `terminal`, `glass`, `dashboard`), light and dark (`looks.ts` says their shape). `Theme` reads the shown shell's. |
| `bundle/site.ts`, `bundle/Site/kinds.ts` | The types the QML is written against: what a shell is given as its `site` (`Site`, `Router`, `Theme`, …), and the shapes of the pages' own data. |
| `bundle/assets/` | Brand, fonts, provider logos (`harnesses/`), screenshots (`shots/`), the page head and `looks.css`. |
| `excerpts/` | Real source shown on the site: each file becomes `Excerpts.<camelName>` (see below). |
| `scripts/build.mjs` | The build: titles and descriptions per route, manifest, head, sitemap, 404. |

## HAL-C2's own QML

`/flows/` runs HAL-C2's real node editor (`LiveFlowEditor` places it),
not a drawing of one. The bricks are copied, unchanged, from a HAL-C2
checkout at the commit `hal-c2.sha` names:

```sh
git -C ~/dev/hal-c2 rev-parse origin/main > hal-c2.sha   # or another branch
mise run vendor-hal-c2                                   # HAL_C2_DIR names another checkout
```

It reads git objects only, so the checkout is left as it is, and the
copies are committed, so a build (and CI) needs no HAL-C2. The bricks
talk to `HalC2.Shell`: they read `Shell.state.flows` (the shape the MC's
flows controller publishes) and send `Shell.dispatch("flow.…", payload)`.
The stand-in answers those in `bundle/HalC2/Shell/flows.ts`; when HAL-C2
changes that protocol, change it there. The bricks are written in
QtQuick's API, which builds beside the site's Ljós API.

## Writing QML for this site

The site is written in Ljós's own API (`ljos migrate` moved it off
QtQuick): `import Ljos.Ui` (with `Ljos.Layout`, `Ljos.Core` for
`` t`…` ``, `Ljos.Controls` where needed), a `Rectangle`'s colour is
`fill`, a `Text` has `format`, `wrap` and `font.size`, presses go to a
`PointerArea` (or `Tap`/`Hover`), and enums are `Key`, `Align`,
`Cursor`, `MouseButton`. `ljos migrate --write bundle` brings older QML
across.

- **Colours, sizes, fonts come from `Theme`**, never literals: the page
  must look right in all four looks and both schemes, and it changes look
  live when the reader switches shell. Use `Theme.canvas`, `surface`,
  `surfaceRaised`, `border`, `divider`, `text`, `textMuted`, `accent`
  (blue), `accent2` (HAL amber in the HAL look), `accent3` (magenta in
  the HAL look), `glow`, `washStart`/`washEnd`, `codeBg`/`codeFg`,
  `focusRing`; type steps `Theme.heroSize`…`captionSize` with their
  `…Line`; spacing `xxs 4, xs 8, s 12, m 16, l 24, xl 32, xxl 48,
  xxxl 64`; radii `radiusSmall/radius/radiusLarge`; fonts
  `Theme.display/sans/mono`. `Theme.brackets` is true in Terminal (square
  corner brackets, flat). Text stays at 10 px or more and at 4.5:1
  against what it stands on, in every look and scheme.
- **A page is a `PageBase`** (a `Column`) with `wide`, `room`, `inset`
  and `scroller`. Lay it out for both `wide` (≥1000 px) and narrow (390 px
  phone). Text wraps (`wrap: Text.WordWrap`, a `width`). Elided text
  carries its whole in `Accessible.description`.
- **Below-the-fold sections go in `Rise { }`** so they ease in once.
- **A page reaches the site through `SiteState.site`**: `.router.go("/flows/")`,
  `.preferences.setShell("glass")` (`hal`, `terminal`, `glass`, `dashboard`),
  `.preferences.shell` (the one shown). It is missing while a page is made
  alone, so guard it with `S.given(SiteState.site)` (see below).
- **Words are translatable**: `t\`Like this\``.
- **Links**: `LinkButton { label; href; primary }` for calls to action,
  `NavLink { label; to }` for words; in-site routes are written as
  `"/shells/"`. Each is an item with `Accessible.role: Accessible.Link`
  and a `href` property, which the page writes as a real `<a href>`.
  Two links in one window that read the same get an `accessibleName`
  of their own (the footer's are "… (footer)").
- **Everything a press reaches takes the keyboard too**:
  `activeFocusOnTab: true`, `Accessible.role`/`name`,
  `Accessible.onPressAction`, and `Keys.onPressed` for Return, Enter and
  Space. It draws a 2 px `Theme.focusRing` while it has `activeFocus`.
  It is at least 24×24, and 44×44 on a phone (`Theme.narrow ?
  Theme.target : …`).
- **Motion**: a colour change that runs on a theme switch or on focus
  takes at most 100 ms; nothing slides in after the page is shown (start
  a `Behavior` once the item stands where it starts). Respect reduced
  motion: `Theme.calm` (animations off or fade-only).
- **Code excerpts**: put the real file in `excerpts/` (e.g.
  `excerpts/glass-shell.qml`), then in QML `import "excerpts.ts" as Excerpts`
  and show `Excerpts.glassShell.html` in a
  `Text { format: Text.RichText; font.family: Theme.mono; font.size: Theme.codeSize; lineHeight: Theme.codeLine; lineHeightMode: Text.FixedHeight; color: Theme.codeFg }`
  on a `Theme.codeBg` panel. `.lines` and `.lang` are there too.
- **Never write a QML file's name whole inside a JS string** (`"X.qml"`):
  the web compiler turns it into an import. Lazy modules are listed in
  `Site/later.js` / `Shells/later.js`.
- **Keep the first load small**: no large images; heavy interactive parts
  go in their own QML file.

### Typed QML

Every file outside `HalC2/Bricks` is typed TypeScript-in-QML (no
`pragma Scripts: JavaScript`), so it builds as `.ljos` once ljos-web
takes it. `ljos check .` in `bundle/` must report no errors:

```sh
cd bundle && ~/dev/ljos-ui/target/debug/ljos check .
```

- **Types live in `.ts` modules**: `site.ts` (the site a shell is
  given), `Site/kinds.ts` (pages' data), `looks.ts` (a look's tokens),
  `HalC2/Shell/flows.ts` and `nodeTypes.ts`, `kept.ts`, `Site/place.ts`.
  Import one `as S` and write `property S.Theme look`,
  `property list<K.Example> examples`,
  `required property K.Example modelData`. No `unknown` or `var`
  property where a type can be said.
- **What a typed file cannot do is plain JavaScript behind a `.d.ts`**:
  `Date` (`HalC2/Shell/clock.js`, `Shells/calendar.js`), the browser's
  history and clipboard (`nav.js`), `localStorage` (`scheme.js`,
  `motion.js`, `shells.js`). Write such a file as a classic script, starting
  `.pragma library`, with no `export`: Ljós on the desktop loads a `.js`
  import as a script, and an ES module there comes out undefined.
- **An object property given nothing is null at run time**, though its
  type says `undefined`: test it with `x !== undefined && S.given(x)`,
  never `x !== undefined` alone. An index may be missing too:
  `list[0] ?? K.noSlot`.
- **No `as` casts, no `null` values**, and interfaces do not `extends`.
- **Ids, not `parent.x`**: `parent` is typed `Item`, so a parent's own
  properties are reached by its id.
- **An inline component sees none of its file's ids**: pass what it
  needs as a typed property (`property S.Theme look: S.noTheme`, given
  `look: shell.look` where it is used).
- **A loaded item's functions cannot be called through `Loader.item`**:
  drive it through a property and hear it through a signal (the shell
  switcher counts presses into `asks`, and `ShellChoices` says
  `showing(open)`).

### Auditing

`ljos audit` (from ljos-ui) checks a scene for accessibility, contrast,
layout and motion. It takes the audited file's folder as the project, so
audit a page through a wrapper at `bundle/`'s root, one per page and
size, and delete the wrappers afterwards (they are not part of the site):

```sh
printf 'import Ljos.Ui\n\nMain { route: "/flows/"; width: 1440; height: 900 }\n' > bundle/Audit_flows.qml
printf 'import Ljos.Ui\n\nMain { route: "/flows/"; width: 390; height: 844 }\n' > bundle/AuditPhone_flows.qml
ljos audit bundle/Audit_flows.qml --matrix full --size 1440x900
ljos audit bundle/AuditPhone_flows.qml --matrix current --size 390x844 --touch
rm bundle/Audit_*.qml bundle/AuditPhone_*.qml
```

What it still reports, on purpose:

- `layout-offscreen` for "Skip to content", which stands above the
  window until Tab reaches it (hiding it by opacity instead fails
  `a11y-hidden-exposed`).
- `content-raw-identifier` for `~/.config/hal-c2/shell/`, a path the
  reader is meant to type.
- `text-raw-markup` on rich text, an audit bug: it looks for
  `textFormat`, which Ljós calls `format`.

## Deploy

GitHub Pages from `.github/workflows/site.yml`: a pull request builds,
a push to `main` builds and deploys. The workflow checks out
`hal-c2/ljos-web` at `ljos-web.sha` and builds it first. The build writes
`CNAME` (`hal-c2.ai`, from `LJOS_SITE_ORIGIN`). To move the site to a
newer ljos-web, change `ljos-web.sha` and check the build and shots.
