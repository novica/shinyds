# Updating shinyds when Designsystemet changes

When a new Designsystemet version is released there are two paths:

- **Automated** — the GitHub Action `.github/workflows/update-components.yml` checks
  weekly (Mondays) for a new upstream release. When it finds one it builds upstream, copies the
  assets, regenerates the demo theme, bumps the version strings (steps 1, 2 and 4 below) and opens a PR whose
  description contains the release notes of every version since the bundled one.
  You then do step 3 on the PR branch: read the notes, fix affected wrappers, push.
  It can also be run manually from the Actions tab (blank version = latest release).
- **Manual** — follow the steps below when you need more control or are working locally.

Current bundled version: **1.25.0**

---

## Manual update procedure

### 1. Build the upstream

```bash
cd ../designsystemet
git fetch --tags
git checkout v<new-version>
pnpm install --frozen-lockfile
pnpm build
```

### 2. Copy assets

```bash
# From the shinyds package root:

# Theme and component CSS are copied as two files: use_designsystemet()
# loads theme.css, or a custom theme instead of it.
cp ../designsystemet/packages/css/dist/theme/designsystemet.css \
   inst/www/css/theme.css
cp ../designsystemet/packages/css/dist/src/index.css \
   inst/www/css/designsystemet.min.css

cp ../designsystemet/packages/web/dist/umd/index.js \
   inst/www/js/designsystemet-web.umd.js
```

The JS bundle **must be the UMD build** (`dist/umd/index.js`), not the ESM build.
ESM bare specifiers don't work in browsers without a bundler.

### 3. Review the upstream changelog and update wrappers

Read the release notes for every version between the bundled one and the new
one (<https://github.com/digdir/designsystemet/releases>, or
`packages/css/CHANGELOG.md` and `packages/web/CHANGELOG.md` in the upstream
checkout). Look for:

- **Markup changes** to existing components (e.g. 1.21.0 changed AvatarStack
  from `<div>` to `<ul>`/`<li>`) — update the matching wrapper in `R/`.
- **New components or attributes** — add a hand-written wrapper, and a binding
  in `inst/www/js/ds-bindings.js` if it should be a Shiny input.
- **Deprecations** — stop emitting deprecated attributes or classes.

All wrappers are hand-written; there is no code generator.

### 4. Bump version strings

In **`R/ds-dependencies.R`**, update `.ds_version` to match the new
Designsystemet version.

Regenerate the demo theme `inst/examples/custom-theme/www/pink.css` with the
matching CLI version (the workflow does this), since token changes land in
generated themes too:

```bash
cd inst/examples/custom-theme
npx -y @digdir/designsystemet@<new-version> --config designsystemet.config.json -y
mv design-tokens-build/pink.css www/pink.css
rm -rf design-tokens design-tokens-build
```

The CLI may migrate `designsystemet.config.json` to a newer schema; keep the
migrated file.

In **`README.md`**, update the Designsystemet version badge, and update
"Current bundled version" at the top of this file.

Do not bump `Version:` in `DESCRIPTION` — release-please manages it.

### 5. Run checks

```r
devtools::document()
devtools::test()
NOT_CRAN=true devtools::test()   # includes shinytest2 browser tests
devtools::check()
```

### 6. Test the example apps

```r
shiny::runApp(system.file("examples/basic",    package = "shinyds"))
shiny::runApp(system.file("examples/faithful", package = "shinyds"))
shiny::runApp(system.file("examples/showcase", package = "shinyds"))
shiny::runApp(system.file("examples/custom-theme", package = "shinyds"))
```

Verify components render correctly and Shiny inputs report values.

---

## Pending for v2

Designsystemet v2 removes or changes markup that shinyds still uses
(see <https://designsystemet.no/en/blog/v2-preparing>). Do these at the first
asset bump whose CSS supports the replacement, or at v2 at the latest:

- **Spinner**: `ds_spinner()` renders `<span class="ds-spinner">`. Move it to
  `<progress class="ds-spinner">` once the bundled CSS styles that (1.25.0 does
  not). Consider a `busy` argument on `ds_button()` for
  `<button aria-busy="true">`, which the CSS already styles.
- **Search**: the `.ds-search` wrapper is removed in v2
  (<https://designsystemet.no/en/blog/search-is-being-removed-what-should-you-do>).
  Rebuild `ds_search()` as an input with `type="search"` and
  `enterkeyhint="search"`, optionally inside `ds_field()` with a label, keeping
  its API and `input$id`.
- **CLI**: v2 replaces the `--main-colors`, `--theme` and similar flags with a
  config file. Update the custom theme docs when the pinned CLI version moves.
- **Toggle group**: `ds_toggle_group()` already uses `focusgroup` and
  `aria-checked`. The default look relies on `data-variant="tertiary"` on the
  buttons; check that the v2 CSS still styles the selected button that way
  (upstream React stops styling toggle items by `data-variant` in v2).
- **Deprecation warnings**: the web bundle logs deprecated markup to the
  console. At the last 1.x bump and at v2, check `app$get_logs()` of all
  example apps and fix every warning.
- **Changelog**: the blog post is a preview. Read the full v2 changelog
  (<https://designsystemet.no/en/changelog>) for changes it leaves out.

## File locations

| What | Where |
|---|---|
| Component CSS | `inst/www/css/designsystemet.min.css` |
| Default theme CSS | `inst/www/css/theme.css` |
| Demo custom theme | `inst/examples/custom-theme/www/pink.css` |
| JS (UMD) asset | `inst/www/js/designsystemet-web.umd.js` |
| Shiny bindings | `inst/www/js/ds-bindings.js` |
| R wrappers | `R/` |

## Troubleshooting

**Components not styled** — check that both `inst/www/css/theme.css` and
`inst/www/css/designsystemet.min.css` were copied and that `ds_dependencies()`
path is correct.

**Web components not working** — ensure the UMD bundle was used, not the ESM build.
Check the browser console for JS errors. Verify `ds-shiny-input` class is on the
element.

**Phantom input errors (`:ds:*`)** — the JS guard in `ds-bindings.js` and the
`zzz.R` handler suppress these. If a new component triggers them, see the
"Behaviour-only modules" section in `CLAUDE.md`.

**Shiny inputs returning NULL** — verify the JS binding's `find()` selector
matches the element's classes, and that `getId()` is defined.
