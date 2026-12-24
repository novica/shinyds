# AGENTS.md

Guidance for AI coding agents working in this repository.

`shinyds` is an R package that wraps the [Designsystemet](https://designsystemet.no) component
library (the Norwegian government's shared design system) for use in Shiny apps. Components come
from two upstream sources, both bundled under `inst/www/`:

- **`@digdir/designsystemet-css`** — HTML elements styled with CSS classes (`ds-button`, `ds-alert`, etc.)
- **`@digdir/designsystemet-web`** — Custom HTML elements with built-in JS behaviour (`<ds-tabs>`, `<ds-pagination>`, `<ds-suggestion>`)

## Common commands

```r
# Load package during development
devtools::load_all()

# Regenerate documentation from roxygen2 comments
devtools::document()

# Run all tests
devtools::test()

# Run shinytest2 browser tests (skipped on CRAN by default)
NOT_CRAN=true devtools::test()
# or a single file:
NOT_CRAN=true testthat::test_file("tests/testthat/test-showcase-shinytest.R")

# Full R CMD check
devtools::check()
```

`devtools::check()` and the shinytest2 suite spawn a headless Chromium via `chromote` — that's the
established way to drive/screenshot this app (`shinytest2::AppDriver`), not `chromium-cli` or a
separate Playwright/Firefox setup. Reuse it for any ad hoc visual verification too.

## Architecture

### R layer (`R/`)

Each R file wraps one or more components using `htmltools::tag()`. Every component calls
`htmltools::attachDependencies(tag, ds_dependencies())` to inject CSS/JS. The helper
`.ds_classes(...)` in `aaa-utils.R` builds the `class` attribute, filtering NULLs. Never use
`paste()` directly for classes.

**Shiny inputs** require two things:
1. The element (or its container, for group-level inputs — see below) must have
   `class = "ds-shiny-input"` (not `shiny-bound-input` — that is reserved for Shiny internals and
   causes binding conflicts)
2. A matching binding registered in `inst/www/js/ds-bindings.js`

**Group-level inputs.** Some inputs aren't reactive as individual elements — a single
`<input type="radio">` or a single chip means nothing on its own; only the group has a
value. For these, put `ds-shiny-input` on the *container*, not the individual elements, and bind
`find()` to the container selector (e.g. `fieldset.ds-shiny-input` for `ds_radio_group()`), reading
the value from whichever child is checked/selected. `ds_radio_group()` +`dsRadioGroupBinding` is
the reference implementation of this pattern — mirrors how Shiny's own `radioButtons()` reports one
value per group. `ds_chip_group()` + `dsChipGroupBinding` is the multi-select version (checked
chip checkboxes → character vector, `NULL` when empty, like `checkboxGroupInput()`). Don't try to
make each individual radio/chip independently reactive, and don't give the child inputs an `id`:
Shiny's built-in checkbox/radio bindings would bind them as separate inputs.

### JS bindings (`inst/www/js/ds-bindings.js`)

Each `Shiny.InputBinding` must define `find()`, `getId()`, `getValue()`, `subscribe()`, and
optionally `setValue()` / `receiveMessage()`. Bindings are registered with priority `true` (higher
than Shiny defaults). The `find()` selector must use `.ds-shiny-input`, never `.shiny-bound-input`.

For custom elements that manage their own internal state on user interaction (e.g. `<ds-tabs>`
handling a tab click), remember that `subscribe()`'s event handler and `setValue()` are two
*separate* code paths — a user click never calls `setValue()`. If some side effect (like firing a
Bootstrap-style event for Shiny's suspend-when-hidden mechanism) needs to happen on every value
change, it must be triggered from both places, not just `setValue()`.

### CSS/JS assets (`inst/www/`)

- `css/theme.css` — default theme (colour scales, typography, size tokens) from the upstream build
- `css/designsystemet.min.css` — component CSS from the upstream build
- `js/designsystemet-web.umd.js` — UMD bundle of web components (must be UMD, not ESM — ESM bare specifiers don't work in browsers without a bundler)
- `js/ds-bindings.js` — hand-written Shiny bindings

`ds_dependencies()` loads the component CSS and both JS files; every component attaches it.
The theme is loaded only by `use_designsystemet()`: `theme.css` by default, or a custom theme CSS
file in the app's `www/` folder passed by URL as `theme =` (an href dependency; Shiny serves it),
which replaces the default (never attach the theme from a component, or
the default would stack under a custom one). `use_designsystemet()` also sets
`data-color-scheme` on `<html>`, which is required to activate CSS custom property tokens.

### CSS class contract

Every component wrapper must apply its `ds-{name}` CSS class or styling won't work. The pattern
for web components (which have their own tag name) is:

```r
class = .ds_classes("ds-tabs", "ds-shiny-input", class)   # web component with binding
class = .ds_classes("ds-field", class)                      # web component, no binding
```

For CSS components (plain HTML tags):

```r
class = .ds_classes("ds-button", if (!is.null(inputId)) "ds-action-button")
```

**Match the upstream markup and attributes, not just the class.** Check the bundled
`designsystemet.min.css` for the selectors a component actually styles before choosing markup or
attributes — a wrong attribute fails silently (the element renders, just in the default style).
Examples: alerts and validation messages take their colour from `data-color`
(`info`/`success`/`warning`/`danger`), not `data-variant`; a chip's selected state comes from a
checked `<input type="checkbox">` inside `<label class="ds-chip">`
(`.ds-chip:has(input:checked)`), not from `aria-pressed` on a `<button>`. Don't add arguments for
attributes the CSS doesn't style. The `Shiny.setInputValue()` approach is only for behaviour-only
module components (see below); plain CSS components like chip use an `InputBinding`.

### Behaviour-only modules and phantom Shiny inputs

The `@digdir/designsystemet-web` UMD bundle includes JavaScript modules that enhance **native HTML
elements** rather than defining custom elements. The affected components are:

- `clickdelegatefor`, `dialog`, `fieldset`, `popover`, `readonly`, `toggle-group`

When these elements appear in the DOM, the bundle's `useId` function assigns auto-generated IDs
(`:ds:1`, `:ds:2`, …) to child elements that have no `id` attribute (e.g. `<legend>` inside
`<fieldset>`). Shiny then picks up these generated IDs as phantom input names, producing errors
like:

```
No handler registered for type :ds:1
key must not be "" or NA
```

Two guards are in place to suppress this:

1. **`R/zzz.R`** — registers a pass-through R input handler for type `"ds"` so Shiny does not error on type lookup.
2. **`inst/www/js/ds-bindings.js`** (top of file) — a `shiny:inputchanged` listener that calls `preventDefault()` on any input whose name starts with `:`, blocking the phantom input before it reaches the server.

Do not remove either guard. If adding a new component backed by a behaviour-only module causes
this error, check whether the module assigns `:ds:*` IDs to any elements and whether those elements
are being picked up by an existing binding. This applies to `ds_radio_group()`'s `<fieldset>` too —
it's covered by the same generic guards.

**Reactivity for ⚠️ components.** Do not use `Shiny.InputBinding` for behaviour-only module
components — the binding fights with what the module is already doing to the element. Instead, add
reactivity via `Shiny.setInputValue()` called from a plain JavaScript event listener, and handle it
on the R side with `observeEvent()`:

```javascript
// in the app or a tags$script() block
document.querySelector('#my_toggle').addEventListener('click', function(e) {
  var btn = e.target.closest('button');
  if (btn) Shiny.setInputValue('my_toggle', btn.value || btn.textContent.trim());
});
```

```r
observeEvent(input$my_toggle, {
  # react to the selected toggle value
})
```

This sidesteps the binding conflict entirely. The behaviour module handles accessibility;
`Shiny.setInputValue` handles reactivity.

### shinytest2 browser tests (`tests/testthat/test-showcase-shinytest.R`)

shinytest2 tests run the showcase app in a headless Chromium browser and are the only tests that
exercise the JS bindings end-to-end. They are skipped by default (shinytest2 calls
`skip_on_cran()` internally); set `NOT_CRAN=true` to run them locally.

**Clicking elements.** `AppDriver$click()` treats its first positional argument as a Shiny input
name and appends `.shiny-bound-input` to the selector — it cannot target custom elements
(`<ds-tab>`, `<ds-pagination>`) or compound CSS selectors. Use `app$run_js()` instead:

```r
app$run_js('document.querySelector("ds-tab[data-value=\'typography\']").click()')
app$wait_for_idle()
```

`app$set_inputs()` works fine for text, select, and checkbox inputs where you only need to test the
binding's read path.

### Updating to a new Designsystemet version

See `UPDATING.md` for the full procedure. All R wrappers and JS bindings are hand-written; there
is no code generator. The short version:

1. Build the upstream: `cd ../designsystemet && git checkout v<version> && pnpm install && pnpm build`
2. Copy assets to `inst/www/`
3. Read the upstream release notes (css and web changelogs) for every version since the bundled one
   and update affected wrappers by hand — markup changes (e.g. AvatarStack `<div>` → `<ul>`/`<li>`
   in 1.21.0), new components/attributes, deprecations
4. Bump `.ds_version` in `R/ds-dependencies.R`, the README badge, and the "Current bundled
   version" line in `UPDATING.md`. Do not touch `Version:` in `DESCRIPTION` (release-please owns it)
5. Rebuild and re-run `devtools::test()` / `NOT_CRAN=true devtools::test()` / `devtools::check()`,
   and smoke-test all five example apps (`examples/basic`, `examples/faithful`, `examples/showcase`,
   `examples/custom-theme`, `examples/layout`)
   with shinytest2 screenshots — visually confirm styling didn't regress, and check
   `app$get_logs()` for console errors.

## Release process (release-please)

This repo uses [release-please](https://github.com/googleapis/release-please) (config:
`release-please-config.json`, baseline: `.release-please-manifest.json`) with Conventional Commits.
`feat:` bumps minor, a breaking-change footer/`!` bumps major, and `fix:`, `docs:`, `perf:` and
`revert:` bump patch. Types marked `hidden` in `changelog-sections` (`chore:`, `ci:`, `refactor:`,
`test:`, `build:`) are not user facing: on their own they do **not** trigger a release (the
release-please log says "No user facing commits found ... skipping").

Squash merges use the PR title as the commit message (repo setting), so the PR title's type is what
release-please sees. To change the type of an already merged PR, add a
`BEGIN_COMMIT_OVERRIDE` / `END_COMMIT_OVERRIDE` block with the corrected message to its description;
release-please picks it up on its next run (the next push to `main`).

Use Conventional Commits for both commit messages and branch names (e.g. `fix/...`,
`feat/...`, `docs/...`) so release-please can parse them correctly.

## AI attribution in commits and PRs

Follow the Linux kernel coding-assistants policy
(<https://docs.kernel.org/process/coding-assistants.html>) for attribution: use your tool's default
attribution text, but as an `Assisted-by:` trailer instead of `Co-Authored-By:` or `Signed-off-by:`.

- Commits end with e.g. `Assisted-by: Claude Opus 5.5 (1M context) <noreply@anthropic.com>`.
- PR descriptions end with e.g. `Assisted-by: [Claude Code](https://claude.com/claude-code)`.
- Never add `Co-Authored-By` or `Signed-off-by`. Signed-off-by is for the human author only.
