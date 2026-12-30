# Modernizing `eightdegrees` for CRAN, R (>= 4.1.0), and `ggplot2` (>= 3.5.0 / 4.0.x)

*   **Author:** David Jebb (@jebbd, `jebbdaithi@gmail.com`)
*   **Status:** Proposed
*   **Date:** 2026-12-30

--------------------------------------------------------------------------------

## Overview

`eightdegrees` provides two discrete colour palettes inspired by Eight Degrees Brewing—`CoreRange` (6 colours) and `Munro` (8 paired colours)—along with `ggplot2` colour and fill scales. The repository has not been updated since February 2021 (`v0.3.1`) and fails under `ggplot2` 4.0.x and `R CMD check --as-cran`.

This design specifies the `0.4.0` CRAN release targeting `R (>= 4.1.0)` and `ggplot2 (>= 3.5.0)` (verified on both `ggplot2` 3.5.x and 4.0.x). It removes `scale_name`, exports bare `core_range_pal()` and `munro_pal()` functions usable directly with `ggplot2` 4.0 theme palettes, adds `direction = 1` / `-1` reversal to palette functions and scales, standardises palette element names without punctuation, trims unused dependencies and assets, repairs CI, and separates CRAN releases from `.9000` development builds and `gh-pages` documentation.

## The Problem

Users installing `eightdegrees` on R >= 4.1.0 with `ggplot2` >= 3.5.0 hit runtime errors or deprecation warnings, and the package fails CRAN incoming checks:

1.  **Broken on current `ggplot2`:** All four scale constructors in [R/scales.R](../../../R/scales.R) pass `scale_name = "manual"` to `ggplot2::discrete_scale()`. `ggplot2` 3.5.0 deprecated `scale_name` and `ggplot2` 4.0.0 removed it, causing every `scale_*()` call to error on `4.x` and warn on `3.5.x`. The wrappers also lack `ggplot2`'s standard `direction = 1` / `-1` reversal parameter, and docs/examples pass `guide = NULL` instead of `guide = "none"`.
2.  **Incompatible with `ggplot2` 4.0 theme palettes:** `CoreRange` and `Munro` are exported as named character vectors, while `core_range_pal()` and `munro_pal()` are documented in [man/functions.Rd](../../../man/functions.Rd) but unexported. Passing a named vector directly to `ggplot2` 4.0's `theme(palette.colour.discrete = Munro)` matches vector names against plot factor levels (rendering unmatched categories as `NA`), and passing `unname(Munro)` slices sequentially (`1:2` = two blues), bypassing the documented 2-colour colour-vision-deficiency (CVD) safe blue-and-orange pair.
3.  **Unfinished element names and hardcoded string indexing:** Eight Degrees Brewing concluded the Irish Munro Series at 6 beers in 2020 and never released #7 or #8. As a result, `Munro` still contains placeholder names (`Missing Pink Value`, `Missing Yellow Value`), punctuation (`Devil's Ladder`), and mismatches (`Fort of na Fianna`, plus `Hurricaine` in `CoreRange`). Inside [R/funcs.R](../../../R/funcs.R), `munro_pal(2)` indexes `Munro` by hardcoded string names—so fixing `"Fort of na Fianna"` silently returns `NA`—and input validation errors on `n = 0` while mishandling `NA`, `NULL`, length > 1, and non-integers.
4.  **CRAN submission blockers and obsolete dependencies:** [DESCRIPTION](../../../DESCRIPTION) declares `LazyData: true` without a `data/` directory, omits `Depends`/`URL`/`BugReports`/`Authors@R`, contains typos (`paletttes`, `{ggplot2}`), and pulls `dplyr`, `knitr`, `rmarkdown`, and `colorBlindness` (last updated in 2021) for a redundant vignette. All manual pages omit `\value{}` (`@return`), [R/scales.R](../../../R/scales.R) has a swapped `\href`, and both `README.Rmd` and duplicated `index.Rmd` link a `CC-0` badge to `CC BY-ND 4.0` while relying on non-CRAN packages (`emo`, `colorblindr`) and shipping static PNGs inside `inst/pngs/`.
5.  **Untested scales, outdated CI, and unsegmented docs/releases:** [tests/testthat/](../../../tests/testthat/) never tests any `scale_*()` function or `ggplot2` plot build, [.github/workflows/R-CMD-check.yaml](../../../.github/workflows/R-CMD-check.yaml) targets retired `ubuntu-20.04` runners and EOL action versions, and a 2021 `pkgdown` build sits committed in `docs/` on `master`.

## Goals

*   **CRAN-ready `0.4.0` release:** Pass `R CMD check --as-cran` with 0 errors, 0 warnings, and 0 notes when remote incoming checks are disabled (local and CI across Linux `oldrel-1`/`release`/`devel`, macOS `release`, Windows `release`), and 0 errors, 0 warnings, and at most 1 expected `New submission` NOTE on Win-builder and macOS-builder; pass `urlchecker::url_check()`.
*   **Dual `ggplot2` 3.5.x and 4.0.x compatibility with zero runtime version guards in `R/`:** Declare `Depends: R (>= 4.1.0)` and `Imports: ggplot2 (>= 3.5.0)`, remove `scale_name` and `guide = NULL`, guard only the `ggplot2 >= 4.0.0` theme integration test with `skip_if(utils::packageVersion("ggplot2") < "4.0.0")`, and verify both `ggplot2` 3.5.x and 4.0.x in CI.
*   **Exported palette functions and directional scales:** Export bare `core_range_pal(n = length(CoreRange), direction = 1)` and `munro_pal(n = length(Munro), direction = 1)` (returning unnamed hex vectors, `n == 0` -> `character(0)`, scalar whole-number validation) usable directly in `ggplot2` 4.0 `theme(palette.*.discrete = ...)`, and add `ggplot2`-standard `direction = 1` / `-1` reversal (and explicit `name` / `aesthetics` parameters) to all six `scale_*()` wrappers, reversing valid colours before trailing `NA` overflow padding so `Munro` `n = 2` preserves the orange/blue pair.
*   **Punctuation-free palette names:** Preserve the 8-colour paired `Munro` palette and 6-colour `CoreRange` palette, fixing the five renamed elements (`Hurricane`, `Fort of the Fianna`, `Devils Ladder`, `Dusty Rose`, `Golden Grass`, while retaining `The Pilgrims Path` unchanged), decoupling `munro_pal(2)` from string-name indexing, and documenting the two unbrewed companion shades in `@details`.
*   **Minimal dependency and asset footprint:** Remove `vignettes/`, `dplyr`, `%>%` pipe usage, `colorBlindness`, `knitr`, `rmarkdown`, `VignetteBuilder`, `index.Rmd`/`index.md`, `inst/examples/examples.R`, and unused PNGs in `inst/pngs/`; rebuild a single reproducible `README.Rmd` using base R, `|>`, `ggplot2`, and local dev-only `colorspace` (storing figures in `man/figures/`).
*   **Release and documentation workflow:** Upgrade GitHub Actions CI, isolate `0.4.0` CRAN submission on a short-lived `release/0.4.0` branch, tag `v0.4.0` and bump `master` to `0.4.0.9000` only after CRAN acceptance, and deploy Bootstrap 5 `pkgdown` documentation to `gh-pages` with `development: { mode: auto }`.

## Non-Goals

*   Supporting R versions below `4.1.0` or `ggplot2` versions below `3.5.0`.
*   Shrinking the `Munro` palette from 8 colours to 6 colours.
*   Adding continuous or interpolated colour scales (`scale_*_c()`, `scale_*_gradientn()`).
*   Shipping custom theme-setting wrappers or full aesthetic themes (`theme_eightdegrees()` / `theme_*_palette()`)—users on `ggplot2 >= 4.0.0` pass bare `munro_pal` / `core_range_pal` directly to `ggplot2::theme()`.
*   Maintaining backward compatibility for callers indexing `CoreRange` or `Munro` by old misspelled or placeholder element names.
*   Bundling an offline R Markdown vignette in the CRAN tarball.

## Open Questions

None — all architectural questions have been resolved.

## Critical User Journeys (CUJs)

### CUJ 1: Applying Discrete Scales on `ggplot2` 3.5.x and 4.0.x

*   **Given:** A user has R >= 4.1.0 and either `ggplot2` 3.5.x or `ggplot2` 4.0.x with `eightdegrees` `0.4.0` installed.
*   **When:** The user builds a `ggplot2` plot with `scale_fill_munro()`, `scale_colour_munro()`, `scale_color_munro()`, `scale_fill_core_range()`, `scale_colour_core_range()`, or `scale_color_core_range()`, including positional legend titles (`scale_fill_munro("Series")`), `n = 2` categories, and `direction = -1`.
*   **Then:** The plot builds with zero warnings or errors; `Munro` with 2 categories maps to `#6F92B2` and `#DC6F14` (reversed to `#DC6F14`, `#6F92B2` when `direction = -1`); requesting more than 6 (`CoreRange`) or 8 (`Munro`) categories emits a warning naming the palette and its maximum length with trailing `NA_character_` (even when `direction = -1`).

### CUJ 2: Configuring `ggplot2` 4.0 Theme Palettes with Bare Palette Functions

*   **Given:** A user on `ggplot2 >= 4.0.0` wants to apply `eightdegrees` palettes globally or per-plot without adding explicit `scale_*()` calls to every layer.
*   **When:** The user passes bare `munro_pal` or `core_range_pal` to `ggplot2::theme(palette.colour.discrete = munro_pal, palette.fill.discrete = core_range_pal)` or `ggplot2::update_theme(...)`. (Users on `ggplot2` 3.5.x apply palettes via `scale_*()` wrappers.)
*   **Then:** Plots render using unnamed hex colours—preserving `munro_pal(2)`'s blue/orange pair instead of failing name-matching against factor levels—with zero runtime version guards in `R/`.

### CUJ 3: Interactive Palette Inspection and Edge-Case Inputs

*   **Given:** A user inspects colours directly in R or passes programmatic counts `n` and `direction` into `core_range_pal()` or `munro_pal()`.
*   **When:** The user calls `munro_pal()` (default `n`), `munro_pal(0)`, `munro_pal(2)`, `munro_pal(2, direction = -1)`, `core_range_pal(8, direction = -1)`, or passes invalid inputs (`n` = `-1`, `NA`, `NaN`, `NULL`, `Inf`, `1e12`, `2.5`, `c(1, 2)`, `"a"`, `TRUE`, `integer(0)`; `direction` = `0`, `2`, `NA`, `"1"`, `TRUE`).
*   **Then:** `munro_pal()` returns all 8 unnamed hex colours; `munro_pal(0)` returns `character(0)`; `munro_pal(2)` returns `c("#6F92B2", "#DC6F14")` (`c("#DC6F14", "#6F92B2")` when `direction = -1`); `core_range_pal(8, direction = -1)` warns and returns the 6 reversed colours followed by two trailing `NA_character_`; invalid inputs fail immediately with validation errors naming the argument and constraint.

### CUJ 4: CRAN Submission, Tagging, and `pkgdown` Site Lifecycle

*   **Given:** CI workflows and `_pkgdown.yml` are updated, and the `0.4.0` release candidate is isolated on `release/0.4.0` while `master` stays on `0.3.1.9000`.
*   **When:** Maintainer runs `R CMD check --as-cran` locally, in CI (Linux `oldrel-1`/`release`/`devel` + `ggplot2` 3.5.x, macOS `release`, Windows `release`), and on Win-builder / macOS-builder, then submits `0.4.0` to CRAN.
*   **Then:** All local/CI checks return 0 errors/warnings/notes (and remote CRAN builders emit at most the expected `New submission` NOTE). After CRAN acceptance, maintainer merges `release/0.4.0` into `master`, tags `v0.4.0` and publishes the GitHub Release (deploying `0.4.0` docs to `gh-pages` root `/`), switches GitHub Pages source to `gh-pages`, deletes `docs/` from `master`, and bumps `master` to `0.4.0.9000` (see Section 6).

## Technical Plan (Architecture)

### System Overview and Data Flow

The package separates immutable colour definitions (`R/palettes.R`), base-R selection and validation logic (`R/funcs.R`), and thin `ggplot2` scale adapters (`R/scales.R`). Exporting bare `function(n, direction = 1)` primitives lets one code path serve `scale_*()` wrappers, `ggplot2` 4.0 `theme(palette.*.discrete = ...)`, and direct base-R usage without any runtime `ggplot2` version branching in `R/`.

```text
  Named Reference Vectors (R/palettes.R)
    CoreRange (6 hexes)    Munro (8 hexes)
             |                    |
             v                    v
  Exported Palette Primitives (R/funcs.R)
    core_range_pal(n = 6, direction = 1)
    munro_pal(n = 8, direction = 1)
      - Validates scalar whole-number n >= 0 and numeric direction in {1, -1}
      - n == 0 -> character(0); Munro n == 2 -> positional c(2L, 5L)
      - Reverses valid selected colours when direction == -1
      - Overflow (n > max): warns naming palette, appends trailing NA_character_
      - Always returns unnamed character vector
             |
             +------------------------------------------+-----------------------------------+
             |                                          |                                   |
             v                                          v                                   v
  ggplot2 Scale Wrappers (R/scales.R)        ggplot2 >= 4.0.0 Theme Palettes     Direct Base-R Use
    scale_{fill,colour,color}_core_range()     theme(palette.colour.discrete =     munro_pal(3, direction = -1)
    scale_{fill,colour,color}_munro()                munro_pal)                    core_range_pal()
      - (name = waiver(), ...,                 update_theme(palette.fill.discrete =
         direction = 1, aesthetics = ...)                   core_range_pal)
      - Validates direction eagerly
      - Calls ggplot2::discrete_scale()
        WITHOUT scale_name
```

### Component Design

#### 1. Palette Data Definitions (`R/palettes.R`)

Export two named character vectors with punctuation removed from all element names (letters, spaces, underscores, or dashes only), removing the dead commented-out `BrightCoreRange` definition and fixing existing typos (`"paried paletted"`, `"8 degrees brewing"`):

| Palette | Old Element Name | New Element Name | Hex Value | Notes |
| --- | --- | --- | --- | --- |
| `CoreRange` | `Hurricaine` | `Hurricane` | `#96B9B3` | Typo fix (other 5 names unchanged: `Howling Gale`, `Amber Ella`, `Knockmealdown`, `Sunburnt Red`, `Barefoot Bohemian`) |
| `Munro` | `Missing Pink Value` | `Dusty Rose` | `#DF93A8` | Unbrewed companion tint |
| `Munro` | `Fort of na Fianna` | `Fort of the Fianna` | `#DC6F14` | Brewery name fix |
| `Munro` | `Missing Yellow Value` | `Golden Grass` | `#E3A428` | Unbrewed companion tint |
| `Munro` | `Devil's Ladder` | `Devils Ladder` | `#C61435` | Punctuation removed (`Hill of the Serpent`, `Glen of Imaal`, `The Pilgrims Path`, `The Black Road` unchanged) |

Keep `@rdname Palettes` (`man/Palettes.Rd` updated in place, avoiding macOS case-insensitive git rename collisions). Document `@format`, `@return`, and `@details` explaining that Eight Degrees Brewing released 6 Munro beers and that `Dusty Rose` and `Golden Grass` are companion tints completing the 8-colour paired palette, plus a note directing `ggplot2` 4.0 `theme()` users to pass `core_range_pal` / `munro_pal` rather than the named vectors. Remove the fragile per-beer `eightdegrees.ie/our-beers/` and `/tag/irish-munro-series/` deep links in favour of plain-text attribution to Eight Degrees Brewing.

#### 2. Palette Primitives (`R/funcs.R`)

Export two bare palette functions with optional `direction = 1` defaulting to forward order so `ggplot2` invokes them as `f(n)` without closure syntax:

*   `core_range_pal(n = length(CoreRange), direction = 1)`
*   `munro_pal(n = length(Munro), direction = 1)`

Public contract:

*   **Validation:** `n` must be a single, non-missing, finite, non-negative whole number within integer range; `direction` must be a single non-missing numeric value equal to `1` or `-1` (rejecting coerced logicals or strings such as `TRUE` or `"1"`). Invalid inputs raise an error naming the argument and constraint.
*   **Zero length:** `n == 0` returns `character(0)` (matching `scales`/`ggplot2` empty-scale convention).
*   **Selection and `Munro` 2-colour pair:** `munro_pal(2)` selects by structural positions `c(2L, 5L)` (`#6F92B2`, `#DC6F14`), decoupled from element display names. Other in-bounds counts select `1..min(n, length(pal))`.
*   **Reversal and overflow invariance:** If `direction == -1`, reverse the selected in-bounds colours *before* handling overflow. If `n > length(pal)`, emit a warning naming the palette (`CoreRange` or `Munro`), requested `n`, and maximum available colours, and append `n - length(pal)` trailing `NA_character_` values so excess slots always stay trailing.
*   **Unnamed output:** Always strip element names before returning so `ggplot2` 4.0 `theme()` never attempts factor-name matching.
*   **Documentation:** Document under `@rdname palette_functions` with `@param n`, `@param direction`, `@return`, `@details` noting `munro_pal(2)`'s CVD-safe pair and post-selection reversal, and runnable `@examples`.

#### 3. `ggplot2` Discrete Scale Wrappers (`R/scales.R`)

Export six scale functions matching `ggplot2`'s `scale_*_brewer()` / `scale_*_viridis_d()` signature convention so positional legend-title calls (`scale_fill_munro("Series")`) keep working on both `ggplot2` 3.5.x and 4.0.x:

*   `scale_fill_core_range(name = ggplot2::waiver(), ..., direction = 1, aesthetics = "fill")`
*   `scale_colour_core_range(name = ggplot2::waiver(), ..., direction = 1, aesthetics = "colour")`
*   `scale_color_core_range <- scale_colour_core_range`
*   `scale_fill_munro(name = ggplot2::waiver(), ..., direction = 1, aesthetics = "fill")`
*   `scale_colour_munro(name = ggplot2::waiver(), ..., direction = 1, aesthetics = "colour")`
*   `scale_color_munro <- scale_colour_munro`

Route the four constructors through one shared internal helper that validates `direction` at scale construction time (not lazily at plot render) and calls `ggplot2::discrete_scale(aesthetics = aesthetics, palette = ..., name = name, ...)` with **no `scale_name` argument**. Forwarding `name = name` explicitly prevents unnamed positional arguments from binding to `scale_name = deprecated()` on `ggplot2` 3.5.x, and exposing `aesthetics` prevents formal-argument collisions when callers override aesthetics (e.g., `c("colour", "fill")`). Consolidate documentation into one `@rdname scales` block with `@param name`, `@param direction`, `@param aesthetics`, `@param ...` referencing `[ggplot2::discrete_scale()]` (fixing the swapped `\href` and duplicate `@param` tags), `@return`, and inline `ggplot2 >= 3.5.0`-safe `@examples` (removing `inst/examples/examples.R`).

#### 4. Package Metadata, Documentation, and Homepage (`DESCRIPTION`, `R/eightdegrees-package.R`, `README.Rmd`, `NEWS.md`)

*   `DESCRIPTION`: Set `Version: 0.4.0` on `release/0.4.0` (and `0.3.1.9000` -> `0.4.0.9000` on `master` post-acceptance); replace legacy `Author:` and `Maintainer:` with `Authors@R` (`jebbdaithi@gmail.com`); fix `Description` typos and single-quote `'ggplot2'`; set `Depends: R (>= 4.1.0)`, `Imports: ggplot2 (>= 3.5.0)`, `Suggests: testthat (>= 3.0.0)` (dropping `dplyr`, `colorBlindness`, `knitr`, `rmarkdown`, `VignetteBuilder`, and `LazyData: true`); keep `License: CC0`; add `URL`, `BugReports`, `Language: en-GB`, `Config/testthat/edition: 3`, and `Roxygen: list(markdown = TRUE)`.
*   Add `R/eightdegrees-package.R` with `"_PACKAGE"` and `@keywords internal` (so `pkgdown` explicit reference indexing does not fail on the package-level topic).
*   Add `NEWS.md` documenting `0.4.0` changes, including the 5 breaking element renames in Section 1 and `n == 0` -> `character(0)`, plus `cran-comments.md` (ignored in `.Rbuildignore`).
*   Remove `vignettes/`, `index.Rmd`, `index.md`, `inst/examples/`, and `inst/pngs/`. Move the hex logo to `man/figures/logo.png` and knit README figures into `man/figures/`.
*   Rebuild `README.Rmd` with `eval = TRUE` (keeping the installation chunk `eval = FALSE`) using base R, `|>`, `ggplot2`, and `colorspace` (a local knit-time dev dependency only; `scales >= 1.4.0` no longer imports `munsell`/`colorspace`). Fix badges (R-CMD-check workflow URL, CC0 1.0 link, `lifecycle.r-lib.org` link; omit the CRAN status badge until after CRAN acceptance to avoid pre-CRAN 404s), update the hex logo `<img>` path to `man/figures/logo.png` with `alt` text, drop `title: "README"` frontmatter, document `scale_*()` and `ggplot2 >= 4.0.0` `theme(palette.*.discrete = ...)` usage (with `guide = "none"`), render CVD swatch comparisons for both full palettes and the 2-colour pair, and include the Eight Degrees Brewing non-affiliation disclaimer.

#### 5. Testing Strategy (`tests/testthat/`)

Adopt `testthat` edition 3 and consolidate legacy test files into `test-palettes.R` and `test-scales.R` (existing `tests/testthat.R` requires no changes):

*   **`test-palettes.R`:** Verify vector lengths, hex format, punctuation-free element names, `n == 0 -> character(0)`, default `n`, `munro_pal(2)` blue/orange pair, `direction = -1` post-selection reversal (including overflow + reversal keeping trailing `NA_character_`), unnamed outputs, palette-named overflow warnings, and strict validation errors on invalid `n` and `direction`.
*   **`test-scales.R`:** Build plots and inspect rendered hex values via `ggplot2::layer_data(p)` across all six `scale_*()` functions, `Munro` at `n = 2`, `direction = 1` and `-1`, positional `name` (`scale_fill_munro("Beer Style")`), `...` forwarding (`guide = "none"`), `expect_no_warning()` on build, scale overflow warnings, eager validation of invalid `direction`, and `aesthetics` override; add a `skip_if(utils::packageVersion("ggplot2") < "4.0.0")`-guarded test verifying `ggplot2::theme(palette.colour.discrete = munro_pal, palette.fill.discrete = core_range_pal)`.

#### 6. CI, `pkgdown`, and Release Lifecycle

*   **`.github/workflows/R-CMD-check.yaml`:** Upgrade to `actions/checkout@v4` and `r-lib/actions/*@v2` (`setup-r`, `setup-r-dependencies`, `check-r-package`) with `args: 'c("--no-manual", "--as-cran")'`, `error-on: '"note"'`, and `_R_CHECK_CRAN_INCOMING_REMOTE_: false`. Run `ubuntu-latest` (`release`, `devel`, `oldrel-1`), `macos-latest` (`release`), `windows-latest` (`release`), plus one `ubuntu-24.04` (`release`) job using the dated Posit Package Manager binary snapshot `https://packagemanager.posit.co/cran/__linux__/noble/2025-08-01` (matching `ggplot2` 3.5.2 and compatible `scales`/`testthat`) with a pre-check guard `stopifnot(utils::packageVersion("ggplot2") >= "3.5.0", utils::packageVersion("ggplot2") < "4.0.0")`.
*   **`_pkgdown.yml` and `.github/workflows/pkgdown.yaml`:** Configure Bootstrap 5, `url: https://jebbd.github.io/eightdegrees/`, `development: { mode: auto }`, and explicit `reference:` groups (`Palettes`, `Palette functions`, `Scales`). Use the standard `r-lib/actions/*@v2` `pkgdown` workflow (`setup-pandoc@v2`, `setup-r@v2`, `setup-r-dependencies@v2` with `extra-packages: any::pkgdown, local::.` and `needs: website`, `pkgdown::build_site_github_pages(new_process = FALSE, install = FALSE)`, and `JamesIves/github-pages-deploy-action` with `clean: false`, `branch: gh-pages`, `folder: docs`, plus `workflow_dispatch`), triggered on pushes to `master` and published releases.
*   **Release and `gh-pages` Cutover Sequence:**
    1. Implement changes on a feature branch, keeping `master` on `0.3.1.9000` (so `master` pushes only ever build `/dev/`).
    2. Cut a short-lived `release/0.4.0` branch setting `Version: 0.4.0`; pass CI, `urlchecker::url_check()`, `pkgdown::build_site()`, Win-builder, and macOS-builder; submit `0.4.0` to CRAN from `release/0.4.0`.
    3. **After CRAN acceptance:** merge `release/0.4.0` into `master`, push tag `v0.4.0` and publish the GitHub Release (deploying `0.4.0` to `gh-pages` root `/`).
    4. Verify `gh-pages` root `/` loads without broken assets or 404s, switch GitHub Pages source from `master /docs` to `gh-pages /(root)`, then remove tracked `docs/` from `master`, add `docs/` to `.gitignore`, add the CRAN status badge, and bump `master` to `0.4.0.9000`.

## Alternatives Considered

### Alternative A: Runtime `packageVersion("ggplot2")` Branching for R >= 3.6 and `ggplot2 < 3.5.0`

*   **Pros:** Preserves compatibility with legacy R 3.6–4.0 environments running `ggplot2 < 3.5.0`.
*   **Cons:** Requires conditional `scale_name` branching inside every scale wrapper, prevents using the native R 4.1 pipe `|>`, and leaves an untested legacy branch on CRAN (where `ggplot2` 4.0.x already requires `R >= 4.1`).
*   **Reason for Rejection:** Targeting `R (>= 4.1.0)` and `ggplot2 (>= 3.5.0)` enables `|>` and eliminates untested legacy compatibility branches.

### Alternative B: Raising `Imports` to `ggplot2 (>= 4.0.0)` or Shipping Guarded 4.0 Theme-Setting Helpers

*   **Pros:** Allows shipping one-call package theme helpers setting `palette.colour.discrete` and `palette.fill.discrete` together (unguarded on `>= 4.0.0`, or runtime-guarded on `>= 3.5.0`).
*   **Cons:** Raising to `>= 4.0.0` blocks environments pinned to `ggplot2` 3.5.x even though `discrete_scale()` works identically on `3.5.0+`; shipping runtime-guarded helpers on `>= 3.5.0` exports functions that error on the package's own minimum declared `ggplot2` version.
*   **Reason for Rejection:** Exporting bare `munro_pal` / `core_range_pal` lets `ggplot2 >= 4.0.0` users call `ggplot2::theme(palette.colour.discrete = munro_pal)` directly with zero runtime version guards in `R/` while preserving `ggplot2` 3.5.x installability.

### Alternative C: Closure-Returning Palette Factories (`pal_munro()(n)`) or `scale_*()`-Only `direction`

*   **Pros:** Closure factories match `scales::pal_*()` conventions; strict 1-arg `*_pal(n)` keeps palette functions single-argument.
*   **Cons:** Closure factories force awkward double-call syntax (`pal_munro()(3)`) for direct users; putting `direction` only on `scale_*()` duplicates reversal logic and creates API asymmetry (`scale_fill_munro(direction = -1)` works while `munro_pal(3, direction = -1)` errors).
*   **Reason for Rejection:** Bare `munro_pal(n = length(Munro), direction = 1)` and `core_range_pal(n = length(CoreRange), direction = 1)` avoid closure indirection, keep reversal logic in one place, and remain directly callable as `f(n)` by `ggplot2`.

### Alternative D: Shrinking `Munro` from 8 Colours to 6 Colours

*   **Pros:** Matches the 6 beers Eight Degrees Brewing released in the Irish Munro Series.
*   **Cons:** Breaks the 8-colour paired palette structure and existing plots relying on 7–8 discrete colours.
*   **Reason for Rejection:** Preserving all 8 colours keeps paired-palette utility while replacing placeholders with colour-dictionary names (`Dusty Rose`, `Golden Grass`) documented as unbrewed companion tints.

### Alternative E: Keeping an R Markdown Vignette (with `colorBlindness` or `colorspace`)

*   **Pros:** Ships an offline article accessible via `browseVignettes("eightdegrees")`.
*   **Cons:** Duplicates `README.md`, adds `knitr`, `rmarkdown`, and `VignetteBuilder` to `DESCRIPTION`, and (with `colorBlindness`, last updated in 2021) pulls extra dependencies (`cowplot`, `gridGraphics`).
*   **Reason for Rejection:** Removing the vignette cuts CRAN check dependencies to `testthat` alone while `README.Rmd` (using local dev-only `colorspace`) renders full CVD comparisons for GitHub and `pkgdown`.

### Alternative F: Skipping CRAN in Favour of `paletteer` or R-universe (or Adding Continuous Scales / Custom Themes)

*   **Pros:** `paletteer`/R-universe avoids recurring CRAN policy maintenance; continuous scales and custom themes expand visible feature count.
*   **Cons:** Skipping CRAN does not meet the direct `install.packages("eightdegrees")` release objective; linear interpolation across qualitative hues produces misleading gradients, and custom aesthetic themes add ongoing maintenance across `ggplot2` 4.0 S7 theme changes.
*   **Reason for Rejection:** Direct CRAN release of `0.4.0` with a minimal qualitative discrete scope is the target; `paletteer` registration can follow post-acceptance.

## Risks & Mitigations

*   **Breaking element-name and `n == 0` changes:** Renaming five exported vector elements (Section 1) turns old name-indexed lookups into `NA`, and `n == 0` changes from an error to `character(0)`. *Mitigation:* Bump minor version to `0.4.0` and list every breaking change prominently in `NEWS.md`.
*   **CRAN incoming review and policy checks:** Initial submissions receive manual review and strict checks on metadata, URLs, and tarball size (`man/figures/` ships in the tarball and `help/figures/`). *Mitigation:* Remove fragile per-beer `eightdegrees.ie` deep links from `R/palettes.R`, verify all remaining links with `urlchecker::url_check()`, keep README PNGs compact, exclude `agy/` and `cran-comments.md` via `.Rbuildignore`, and isolate `0.4.0` on `release/0.4.0` until acceptance.
*   **Finite discrete palette capacity (6 / 8 colours):** Mapping more than 6 (`CoreRange`) or 8 (`Munro`) discrete levels cannot be satisfied without recycling or interpolation. *Mitigation:* Emit a palette-named warning and append trailing `NA_character_` consistently under both `direction = 1` and `direction = -1`.
*   **GitHub Actions `gh-pages` write permissions and 3.5.x snapshot drift:** `pkgdown.yaml` requires `permissions: contents: write` to push to `gh-pages`, and the dated P3M snapshot for `ggplot2` 3.5.x can eventually drift as `ubuntu-24.04` ages. *Mitigation:* Scope `contents: write` strictly to `pkgdown.yaml` (leaving `R-CMD-check.yaml` read-only), pin the 3.5.x job explicitly to `ubuntu-24.04` with a version guard, and migrate/retire the 3.5.x job once `ggplot2` 3.5.x falls out of support.

## Non-Functional Requirements

*   **Tarball and Dependency Footprint:** Restrict `Imports` to `ggplot2 (>= 3.5.0)` and `Suggests` to `testthat (>= 3.0.0)`. Moving README images from non-standard `inst/pngs/` to standard `man/figures/` (which `R CMD build` and `R CMD INSTALL` include in the tarball and `help/figures/`) and deleting `vignettes/` and `inst/examples/` keeps the installed package compact.
*   **Backward Compatibility:** Renaming the five palette elements in Section 1 and changing `n == 0` from an error to `character(0)` are intentional breaking changes documented in `NEWS.md` for `0.4.0`.
*   **Rollout and Rollback:**
    *   *CRAN rejection:* Commit requested fixes on `release/0.4.0` and re-submit `0.4.0` without creating tags, altering `master`, or incrementing the version number.
    *   *`pkgdown` cutover failure:* Because `docs/` is removed from `master` only after `gh-pages` root `/` is verified, revert GitHub Pages source to the pre-deletion `master` commit if the new site fails to load.

## Future Improvements

*   **`paletteer` registration:** After `0.4.0` is accepted on CRAN, submit a pull request to register `eightdegrees` palettes in the `paletteer` registry.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

### Phase 0: Local Development Environment Prerequisite

Upgrade system R on macOS (from `4.0.1` to the current R release) and install/update local development packages: `ggplot2` (4.0.x), `devtools`, `roxygen2`, `testthat` (>= 3.0.0), `rcmdcheck`, `urlchecker`, `pkgdown` (>= 2.1.0), `knitr`, `rmarkdown`, and `colorspace`.

### Phase 1: Core Package Metadata, R Code, and Generated Docs

*Checkpoint:* `roxygen2::roxygenise()` succeeds with 0 warnings and `devtools::load_all()` loads all 10 exported symbols.

#### 1. `DESCRIPTION` (Modify)

*   **Type / Scope:** Package metadata and dependencies.
*   **Proposed Changes:**
    *   Metadata: Set `Version: 0.3.1.9000` on `master` (and `0.4.0` on `release/0.4.0`); update `Title: Eight Degrees Brewing Colour Palettes`; replace `Author:` and `Maintainer:` with `Authors@R: person("David", "Jebb", email = "jebbdaithi@gmail.com", role = c("aut", "cre"))`; set verbatim `Description: Discrete colour palettes and 'ggplot2' scales inspired by the core range and Irish Munro series from Eight Degrees Brewing.`; keep `License: CC0` and `Encoding: UTF-8`.
    *   Dependencies: Add `Depends: R (>= 4.1.0)`; pin `Imports: ggplot2 (>= 3.5.0)`; set `Suggests: testthat (>= 3.0.0)`.
    *   Removed fields: Delete `LazyData: true`, `VignetteBuilder: knitr`, and removed `Suggests` entries (`dplyr`, `colorBlindness`, `knitr`, `rmarkdown`).
    *   Tooling config: Add `URL: https://github.com/jebbd/eightdegrees, https://jebbd.github.io/eightdegrees/`, `BugReports: https://github.com/jebbd/eightdegrees/issues`, `Language: en-GB`, `Config/testthat/edition: 3`, and `Roxygen: list(markdown = TRUE)`.

#### 2. `.Rbuildignore`, `.gitignore`, and `.DS_Store` (Modify / Untrack)

*   **Type / Scope:** Build exclusions and git tracking hygiene.
*   **Proposed Changes:**
    *   `.Rbuildignore`: Anchor `^README\.Rmd$`; add `^AGENTS\.md$` (excludes agent workflow rules), `^agy$` (excludes `agy/` design documents from CRAN builds), `^\.DS_Store$` (excludes local macOS metadata files from CRAN tarballs), `^cran-comments\.md$`, `^README\.html$`, and `^README_files$`; keep `^.*\.Rproj$`, `^\.Rproj\.user$`, `^LICENSE\.md$`, `^\.github$`, `^_pkgdown\.yml$`, `^docs$`, and `^pkgdown$`; remove obsolete `^index\.R*md$`, `^doc$`, and `^Meta$`.
    *   `.gitignore`: Add `*.tar.gz`, `*.Rcheck/`, and `README.html` now; add `docs/` in Phase 5 when tracked `docs/` is removed from `master`.
    *   `.DS_Store`: Untrack via `git rm --cached .DS_Store` so macOS Finder metadata is excluded from future commits (with `.gitignore` and `.Rbuildignore` excluding local copies from commits and CRAN tarballs).

#### 3. `R/eightdegrees-package.R` (Create)

*   **Type / Scope:** Package-level roxygen documentation.
*   **Proposed Changes:** Add `"_PACKAGE"` documentation block with `@keywords internal` so `?eightdegrees` exists without triggering missing-topic errors under `_pkgdown.yml`'s explicit `reference:` index.

#### 4. `R/palettes.R` (Modify)

*   **Type / Scope:** Exported palette vectors and roxygen documentation.
*   **Proposed Changes:**
    *   Vectors: Apply the 5 element renames defined in Component 1 (`CoreRange`: `Hurricane`; `Munro`: `Dusty Rose`, `Fort of the Fianna`, `Golden Grass`, `Devils Ladder`) with unchanged hex values; delete the commented-out `BrightCoreRange` block.
    *   Documentation: Keep `@rdname Palettes`; fix existing `"paried paletted"` and `"8 degrees brewing"` typos; remove fragile per-beer `eightdegrees.ie/our-beers/` and `/tag/irish-munro-series/` deep links in favour of plain-text attribution to Eight Degrees Brewing; add `@format`, `@return`, and `@details` explaining the 6 brewed Munro beers vs. 2 companion tints and directing `ggplot2 >= 4.0.0` `theme()` users to pass `core_range_pal` / `munro_pal` instead of the named vectors.

#### 5. `R/funcs.R` (Modify)

*   **Type / Scope:** Exported palette primitives and internal argument validators.
*   **Proposed Changes:**
    *   Exports: Export `core_range_pal(n = length(CoreRange), direction = 1)` and `munro_pal(n = length(Munro), direction = 1)` under `@rdname palette_functions`.
    *   Validators: Add internal `.validate_n(n)` checking `is.numeric(n) && length(n) == 1L && !is.na(n) && is.finite(n) && n >= 0 && n <= .Machine$integer.max && n == trunc(n)` (failing with `call. = FALSE` naming `n` and the constraint), and internal `.validate_direction(direction)` checking `is.numeric(direction) && length(direction) == 1L && !is.na(direction) && direction %in% c(1, -1)` (failing with `call. = FALSE` naming `direction` and valid values `1` or `-1`).
    *   Selection, reversal, and overflow: Return `character(0)` for `n == 0`; for `munro_pal(2)` select by positional indices `c(2L, 5L)`; for other positive `n`, select `seq_len(min(n, length(pal)))`; apply `rev()` to the selected valid colours if `direction == -1`; if `n > length(pal)`, warn (`Insufficient values in <Palette> palette: <n> needed, only <max> available.`, `call. = FALSE`) and append `rep(NA_character_, n - length(pal))` after reversal; always return unnamed hex vectors (via `unname()`).
    *   Documentation: Add `@param n`, `@param direction`, `@return` (`A character vector of hexadecimal colour codes.`), `@details` (documenting `munro_pal(2)` CVD-safe blue/orange selection and post-selection reversal), and runnable `@examples` (`core_range_pal()`, `munro_pal(2)`, `munro_pal(4, direction = -1)`).

#### 6. `R/scales.R` (Modify) and `inst/examples/examples.R` (Delete)

*   **Type / Scope:** Exported `ggplot2` discrete scale wrappers (inline `examples.R` *before* deleting it).
*   **Proposed Changes:**
    *   Internal helper: Add `.eightdegrees_discrete_scale(aesthetics, pal_fn, direction, name, ...)` that calls `.validate_direction(direction)` eagerly, builds `palette` (`pal_fn` when `direction == 1` else `function(n) pal_fn(n, direction = -1)`), and calls `ggplot2::discrete_scale(aesthetics = aesthetics, palette = palette, name = name, ...)` without `scale_name`.
    *   Exports: Update all six scale functions (`scale_fill_core_range`, `scale_colour_core_range`, `scale_color_core_range`, `scale_fill_munro`, `scale_colour_munro`, `scale_color_munro`) to `(name = ggplot2::waiver(), ..., direction = 1, aesthetics = "fill"|"colour")`.
    *   Documentation: Consolidate into one `@rdname scales` block with `@param name`, `@param direction`, `@param aesthetics`, `@param ...` linking `[ggplot2::discrete_scale()]` (fixing the swapped `\href` and duplicate `@param` tags), `@return` (`A discrete ggplot2 scale object.`), and inline `ggplot2 >= 3.5.0`-safe `@examples` (using `iris` + `ggplot2`, guarding any `ggplot2 >= 4.0.0` theme example with `if (utils::packageVersion("ggplot2") >= "4.0.0")`); delete `inst/examples/examples.R`.

#### 7. Legacy Vignette & Generated Rd/NAMESPACE Updates

*   **Type / Scope:** Generated documentation and removed vignette files.
*   **Proposed Changes:**
    *   Delete `vignettes/eightdegrees.Rmd`, `vignettes/.gitignore`, and legacy `man/functions.Rd` *before* running `roxygen2::roxygenise()`.
    *   Run `roxygen2::roxygenise()` to update `NAMESPACE` (10 exported symbols), update `man/Palettes.Rd` and `man/scales.Rd` in place, and create `man/palette_functions.Rd` and `man/eightdegrees-package.Rd`.

### Phase 2: Unit and Integration Test Suite

*Checkpoint:* `devtools::test()` passes all tests with 0 warnings and 0 skips on local `ggplot2` 4.0.x (existing `tests/testthat.R` already matches the standard 3-line runner and requires no changes).

#### 8. Legacy Test Files (Delete)

*   **Type / Scope:** Legacy unit tests (`tests/testthat/test-n_gt_0.R`, `tests/testthat/test-test-return.R`, `tests/testthat/test-test-warnings.R`).
*   **Proposed Changes:** Delete all three files (doubled filenames, duplicate `test_that()` titles, obsolete `"manual scale"` / `n == 0` error assertions).

#### 9. `tests/testthat/test-palettes.R` (Create)

*   **Type / Scope:** Unit tests for palette vectors and exported palette functions.
*   **Proposed Changes:**
    *   Vector checks: Assert lengths (`6` and `8`), hex regex `^#[0-9A-F]{6}$`, and element names matching `^[A-Za-z _-]+$`.
    *   Function checks: Assert `n == 0` -> `character(0)`, default `n`, `n = 1..max`, `munro_pal(2)` -> `c("#6F92B2", "#DC6F14")`, `munro_pal(2, direction = -1)` -> `c("#DC6F14", "#6F92B2")`, unnamed outputs, and overflow warnings (`core_range_pal(8)`, `munro_pal(10)`, `core_range_pal(8, direction = -1)`, `munro_pal(10, direction = -1)`) confirming reversed valid colours with trailing `NA_character_`.
    *   Validation errors: Assert errors for invalid `n` (`-1`, `NA`, `NaN`, `NULL`, `Inf`, `-Inf`, `1e12`, `2.5`, `c(1, 2)`, `"a"`, `TRUE`, `integer(0)`) and invalid `direction` (`0`, `2`, `NA`, `"1"`, `TRUE`).

#### 10. `tests/testthat/test-scales.R` (Create)

*   **Type / Scope:** Integration tests against `ggplot2::layer_data(p)`.
*   **Proposed Changes:**
    *   Scale rendering: Build `ggplot2` plots with `data.frame()` and `|>` and verify `ggplot2::layer_data(p)` colour/fill hex values under `expect_no_warning()` across all six `scale_*()` functions, `Munro` at `n = 2`, `direction = 1` and `-1`, positional `name` (`scale_fill_munro("Beer Style")`), `...` forwarding (`guide = "none"`), scale overflow warnings (>6 `CoreRange`, >8 `Munro`), eager error on invalid `direction`, and `aesthetics` override.
    *   `ggplot2 >= 4.0.0` theme test: Guarded with `skip_if(utils::packageVersion("ggplot2") < "4.0.0")`, verify `ggplot2::layer_data(p)` on plots using `ggplot2::theme(palette.colour.discrete = munro_pal, palette.fill.discrete = core_range_pal)` renders expected unnamed hex values (including `n = 2` blue/orange for `Munro`).

### Phase 3: Homepage, Figures, Changelog, and CRAN Notes

*Checkpoint:* `devtools::build_readme()`, `urlchecker::url_check()`, and local `rcmdcheck` (with `_R_CHECK_CRAN_INCOMING_REMOTE_=false`) pass with 0 errors, 0 warnings, and 0 notes.

#### 11. `man/figures/logo.png`, `man/figures/README-*.png` (Create) and `inst/pngs/*` (Delete)

*   **Type / Scope:** Package logo and knitted README figures (copy logo *before* deleting `inst/pngs/`).
*   **Proposed Changes:** Copy `inst/pngs/hex_sticker.png` to `man/figures/logo.png`; delete all five files in `inst/pngs/` (`colorblind_grid.png`, `core_range.png`, `hex_sticker.png`, `logo.svg`, `munro.png`) once `README.Rmd` knits `man/figures/README-*.png`.

#### 12. `README.Rmd`, `README.md` (Modify) and `index.Rmd`, `index.md` (Delete)

*   **Type / Scope:** Primary GitHub and `pkgdown` homepage.
*   **Proposed Changes:**
    *   Frontmatter & logo: Remove `title: "README"` YAML header; add `# eightdegrees <img src="man/figures/logo.png" align="right" height="139" alt="" />`.
    *   Badges: Use R-CMD-check workflow badge (`/actions/workflows/R-CMD-check.yaml/badge.svg`), CC0 badge pointing to `https://creativecommons.org/publicdomain/zero/1.0/`, and lifecycle badge pointing to `https://lifecycle.r-lib.org/articles/stages.html#stable`; remove hardcoded `0.3.1` badge and omit the CRAN status badge until post-acceptance.
    *   Code & plots: Set `fig.path = "man/figures/README-"` and `eval = TRUE` globally, marking the CRAN + GitHub install chunk `eval = FALSE`; remove `emo`, `colorblindr`, `tidyverse`, `ggridges`, and `patchwork`; use base R + `|>` + `ggplot2` (`guide = "none"`) for `geom_tile()` palette swatches and base `iris` `geom_point()`/`geom_violin()` plots; show `ggplot2 >= 4.0.0` `theme(palette.colour.discrete = munro_pal)` usage; render colour-vision deficiency (CVD) comparisons for both full palettes and the 2-colour pair using local dev-only `colorspace` (`colorspace::swatchplot(..., cvd = TRUE)` or `geom_tile()` + `facet_wrap()` across Original/Deutan/Protan/Desaturated); include the Eight Degrees Brewing non-affiliation disclaimer and apply plain-text fallback if `eightdegrees.ie` fails `urlchecker::url_check()`.
    *   Knit & deduplicate: Knit `README.md` via `devtools::build_readme()` and delete `index.Rmd` and `index.md` so GitHub and `pkgdown` render from `README.md`.

#### 13. `NEWS.md` and `cran-comments.md` (Create)

*   **Type / Scope:** Release changelog and CRAN submission log.
*   **Proposed Changes:**
    *   `NEWS.md`: Document `eightdegrees 0.4.0` breaking changes (5 element renames from Component 1, `n == 0 -> character(0)`), new `R (>= 4.1.0)` and `ggplot2 (>= 3.5.0)` floors, `scale_name` removal, exported `core_range_pal()`/`munro_pal()`, `direction` and `aesthetics` parameters, and vignette removal.
    *   `cran-comments.md`: Record initial CRAN submission (`0.4.0`), checked environments (local macOS; GitHub Actions Linux `oldrel-1`/`release`/`devel` + `ggplot2` 3.5.x, macOS `release`, Windows `release`; Win-builder; macOS-builder), and observed check results (noting only the expected `New submission` NOTE on remote incoming checks).

### Phase 4: `pkgdown` Configuration, CI Workflows, and CRAN Submission

*Checkpoint:* `pkgdown::check_pkgdown()` and `pkgdown::build_site()` succeed locally; GitHub Actions `R-CMD-check.yaml` passes all 6 matrix jobs; Win-builder and macOS-builder return 0 errors, 0 warnings, and at most 1 expected `New submission` NOTE.

#### 14. `_pkgdown.yml` (Modify)

*   **Type / Scope:** `pkgdown` site configuration.
*   **Proposed Changes:** Populate with `url: https://jebbd.github.io/eightdegrees/`, Bootstrap 5 (`template: { bootstrap: 5 }`), `development: { mode: auto }`, and explicit `reference:` sections with exact `contents:` selectors:
    *   `Palettes`: `c(CoreRange, Munro)`
    *   `Palette functions`: `c(core_range_pal, munro_pal)`
    *   `Scales`: `starts_with("scale_")`

#### 15. `.github/workflows/R-CMD-check.yaml` (Modify)

*   **Type / Scope:** Continuous integration workflow.
*   **Proposed Changes:**
    *   Replace retired `ubuntu-20.04` / v1–v2 actions with `actions/checkout@v4` and `r-lib/actions/*@v2` (`setup-r`, `setup-r-dependencies`, `check-r-package`) using `args: 'c("--no-manual", "--as-cran")'`, `error-on: '"note"'`, and `env: _R_CHECK_CRAN_INCOMING_REMOTE_: false`.
    *   Matrix: `ubuntu-latest` (`release`, `devel`, `oldrel-1`), `macos-latest` (`release`), `windows-latest` (`release`), plus one `ubuntu-24.04` (`release`) job using Posit Package Manager snapshot `https://packagemanager.posit.co/cran/__linux__/noble/2025-08-01` and a pre-check guard `stopifnot(utils::packageVersion("ggplot2") >= "3.5.0", utils::packageVersion("ggplot2") < "4.0.0")` to verify the `3.5.x` floor alongside the `4.0.x` jobs.

#### 16. `.github/workflows/pkgdown.yaml` (Create)

*   **Type / Scope:** Automated `pkgdown` deployment workflow (`permissions: contents: write`).
*   **Proposed Changes:** Use the standard `r-lib/actions/*@v2` `pkgdown` workflow (`actions/checkout@v4`, `r-lib/actions/setup-pandoc@v2`, `r-lib/actions/setup-r@v2`, `r-lib/actions/setup-r-dependencies@v2` with `extra-packages: any::pkgdown, local::.` and `needs: website`, `pkgdown::build_site_github_pages(new_process = FALSE, install = FALSE)`, and `JamesIves/github-pages-deploy-action` with `clean: false`, `branch: gh-pages`, `folder: docs`), triggered on pushes to `master`, published GitHub releases, and `workflow_dispatch`.

### Phase 5: Post-CRAN Release, `gh-pages` Cutover, and Dev Bump

*Checkpoint:* `0.4.0` is live on CRAN and `gh-pages` root `/`; `master` is at `0.4.0.9000` with `/dev/` published and `devtools::install_github("jebbd/eightdegrees")` installing `0.4.0.9000` without errors.

#### 17. `docs/*` (Delete from `master`) and Post-Acceptance Release Steps

*   **Type / Scope:** Legacy committed `pkgdown 1.6.1` site output (28 tracked files under `docs/`), release tag, and dev bump.
*   **Proposed Changes:** Only *after* CRAN accepts `0.4.0` from `release/0.4.0`:
    1. Merge `release/0.4.0` into `master`, push tag `v0.4.0`, and publish GitHub Release (triggering `pkgdown.yaml` to deploy `0.4.0` to `gh-pages` root `/`).
    2. Verify `https://jebbd.github.io/eightdegrees/` loads without broken assets or 404s, then switch GitHub Pages source from `master /docs` to `gh-pages /(root)`.
    3. Delete tracked `docs/*` from `master`, add `docs/` to `.gitignore`, add the CRAN status badge to `README.Rmd` (re-knitting `README.md`), and bump `DESCRIPTION` on `master` to `0.4.0.9000`.

### Verification Plan

*   **Documentation, Site, and URL Checks:** Run `roxygen2::roxygenise()`, `devtools::build_readme()`, `pkgdown::check_pkgdown()`, `pkgdown::build_site()`, and `urlchecker::url_check()` locally, confirming 0 warnings and 0 broken links.
*   **Unit & Integration Tests:** Run `devtools::test()` on both `ggplot2` 4.0.x (local + CI) and `ggplot2` 3.5.x (CI), confirming all tests pass across `test-palettes.R` and `test-scales.R` (with the `ggplot2 >= 4.0.0` theme test passing on `4.0.x` and skipped on `3.5.x`).
*   **CRAN Compliance Checks:**
    *   Local and GitHub Actions (`_R_CHECK_CRAN_INCOMING_REMOTE_=false`) across Linux (`oldrel-1`, `release`, `devel`, and `ggplot2` 3.5.x), macOS (`release`), and Windows (`release`): 0 errors, 0 warnings, and 0 notes.
    *   Remote CRAN incoming checks (`devtools::check_win_devel()`, `devtools::check_win_release()`, `devtools::check_mac_release()`): 0 errors, 0 warnings, and at most 1 expected `New submission` NOTE documented in `cran-comments.md`.
*   **Post-Acceptance Release and Site Verification:**
    1. Tag `v0.4.0` and publish GitHub Release; confirm `pkgdown.yaml` deploys `0.4.0` to `gh-pages` root `/` without errors and switch GitHub Pages source to `gh-pages`.
    2. Delete `docs/` from `master`, add `docs/` to `.gitignore`, bump `DESCRIPTION` to `0.4.0.9000`, and confirm `pkgdown.yaml` publishes dev docs to `/dev/` without overwriting `/`.
    3. Verify `devtools::install_github("jebbd/eightdegrees")` installs `0.4.0.9000` from `master` without errors.

--------------------------------------------------------------------------------

<!-- Provenance: Indicates initial structural drafting via EGM. -->

*Drafted with EGM*
