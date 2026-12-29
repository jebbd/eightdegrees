# Modernizing `eightdegrees` for CRAN, R (>= 4.1.0), and `ggplot2` (>= 3.5.0 / 4.0.x)

*   **Author:** David Jebb (@jebbd, `jebbdaithi@gmail.com`)
*   **Status:** Proposed
*   **Date:** 2026-12-29

--------------------------------------------------------------------------------

## Overview

`eightdegrees` is an R package providing two discrete colour palettes inspired by Eight Degrees Brewing: `CoreRange` (6 colours) and `Munro` (8 paired colours), along with `ggplot2` colour and fill scales. The repository has not been updated since February 2021 (`v0.3.1`) and currently fails on current `ggplot2` (`4.0.5`) and modern `R CMD check --as-cran`.

This design specifies the changes required to modernize `eightdegrees` for CRAN release `0.4.0` on `R (>= 4.1.0)` and `ggplot2 (>= 3.5.0)` (tested on both `ggplot2` 3.5.x and 4.0.x): removing `scale_name`, exporting bare palette functions (`core_range_pal()`, `munro_pal()`) usable directly with `ggplot2` 4.0 theme palettes without shipping custom theme-setting wrappers, adding `direction = 1` / `-1` to `scale_*()`, cleaning palette element names, removing unnecessary dependencies and tarball bloat, repairing CI, and separating CRAN releases, `.9000` development builds, and `pkgdown` documentation across git tags and branches.

## The Problem

Users installing `eightdegrees` in modern R environments hit immediate runtime failures, and the package cannot pass CRAN incoming checks in its current state:

1. **Broken on current `ggplot2`:** All four scale constructors in [R/scales.R](../../../R/scales.R) pass `scale_name = "manual"` to `ggplot2::discrete_scale()`. `ggplot2` 3.5.0 deprecated `scale_name`, and `ggplot2` 4.0.0 removed it, causing every `scale_*()` call to error on `ggplot2` 4.x and warn on 3.5.x. Examples and docs also pass `guide = NULL` instead of `guide = "none"`.
2. **Incompatible with `ggplot2` 4.0 theme palettes:** `CoreRange` and `Munro` are exported as named character vectors, while `core_range_pal()` and `munro_pal()` are documented in [man/functions.Rd](../../../man/functions.Rd) but unexported. Passing a named vector directly to `ggplot2` 4.0's `theme(palette.colour.discrete = Munro)` matches vector names against plot factor levels (rendering unmatched categories as `NA`), and passing `unname(Munro)` slices sequentially (`1:2` = two blues), bypassing the documented 2-colour colourblind-safe blue-and-orange pair.
3. **Unfinished element names and fragile internal indexing:** Eight Degrees Brewing concluded the Irish Munro Series at 6 beers in 2020 and never released #7 or #8. As a result, `Munro` still contains placeholder names (`Missing Pink Value`, `Missing Yellow Value`), punctuation (`Devil's Ladder`), and mismatches (`Fort of na Fianna`, plus `Hurricaine` in `CoreRange`). Inside [R/funcs.R](../../../R/funcs.R), `munro_pal(2)` indexes `Munro` by hardcoded string names—so fixing `"Fort of na Fianna"` silently returns `NA`—and input validation mishandles `n = 0`, `NA`, `NULL`, length > 1, and non-integers.
4. **CRAN submission blockers and obsolete dependencies:** [DESCRIPTION](../../../DESCRIPTION) declares `LazyData: true` without a `data/` directory, omits `Depends`/`URL`/`BugReports`/`Authors@R`, contains typos (`paletttes`, `{ggplot2}`), and pulls `dplyr`, `knitr`, `rmarkdown`, and unmaintained `colorBlindness` (2021) for a redundant vignette. All manual pages omit `\value{}` (`@return`), [R/scales.R](../../../R/scales.R) has a swapped `\href`, and both `README.Rmd` and duplicated `index.Rmd` link a `CC-0` badge to `CC BY-ND 4.0` while relying on non-CRAN packages (`emo`, `colorblindr`) and shipping PNGs inside `inst/pngs/`.
5. **Untested scales, dead CI, and unsegmented docs/releases:** [tests/testthat/](../../../tests/testthat/) never tests any `scale_*()` function or `ggplot2` plot build, [.github/workflows/R-CMD-check.yaml](../../../.github/workflows/R-CMD-check.yaml) targets retired `ubuntu-20.04` runners and EOL action versions, and a 2021 `pkgdown` build sits committed in `docs/` on `master`.

## Goals

*   **CRAN-ready `0.4.0` release:** Pass `R CMD check --as-cran` with 0 errors, 0 warnings, and 0 notes on R-oldrel, R-release, and R-devel across Linux, macOS, and Windows, and pass `urlchecker::url_check()`.
*   **Dual `ggplot2` 3.5.x and 4.0.x compatibility with zero runtime version guards in `R/`:** Declare `Depends: R (>= 4.1.0)` and `Imports: ggplot2 (>= 3.5.0)`, remove `scale_name` and `guide = NULL`, guard only `ggplot2 >= 4.0.0`-specific theme tests with `utils::packageVersion("ggplot2") >= "4.0.0"`, and verify both `ggplot2` 3.5.x and 4.0.x in CI.
*   **Clean public palette and scale API:** Export bare `core_range_pal()` and `munro_pal()` functions (returning unnamed hex vectors with `n == 0` returning `character(0)` and strict scalar-integer validation) usable directly in `ggplot2` 4.0 `theme(palette.*.discrete = ...)`, and add `ggplot2`-standard `direction = 1` / `-1` reversal to all `scale_*()` wrappers (reversing post-selection so `Munro` `n = 2` preserves the orange/blue pair).
*   **Clean, punctuation-free palette names:** Preserve the 8-colour paired `Munro` palette and 6-colour `CoreRange` palette with punctuation-free names (`Hurricane`, `Fort of the Fianna`, `Devils Ladder`, `The Pilgrims Path`, `Dusty Rose`, `Golden Grass`), decouple `munro_pal(2)` from string-name indexing, and document the two unbrewed companion shades transparently.
*   **Minimal dependency and tarball footprint:** Remove `vignettes/`, `dplyr`, `magrittr`, `colorBlindness`, `knitr`, `rmarkdown`, `VignetteBuilder`, `index.Rmd`/`index.md`, `inst/examples/examples.R`, and `inst/pngs/` bloat; rebuild a single reproducible `README.Rmd` using base R, `|>`, `ggplot2`, and `colorspace` (storing figures in `man/figures/`).
*   **Sustainable release and documentation workflow:** Upgrade local system R (not Docker) and dev packages before implementation, modernize GitHub Actions CI, cut `v0.4.0` tag and bump `master` to `0.4.0.9000` only after CRAN acceptance, and host Bootstrap 5 `pkgdown` documentation on a separate `gh-pages` branch with `development: mode: auto`.

## Non-Goals

*   Supporting R versions below `4.1.0` or `ggplot2` versions below `3.5.0`.
*   Shrinking the `Munro` palette from 8 colours to 6 colours.
*   Adding continuous or interpolated colour scales (`scale_*_c()`, `scale_*_gradientn()`).
*   Shipping custom theme-setting wrappers or full aesthetic themes (`theme_eightdegrees()` / `theme_*_palette()`)—users on `ggplot2 >= 4.0.0` pass bare `munro_pal` / `core_range_pal` directly to `ggplot2::theme()`.
*   Maintaining backwards compatibility for callers indexing `CoreRange` or `Munro` by old misspelled or placeholder element names.
*   Bundling an offline R Markdown vignette in the CRAN tarball.
*   Using Docker for the local R development toolchain.

## Open Questions

None — all architectural questions have been resolved.

## Critical User Journeys (CUJs)

### CUJ 1: Applying Discrete Scales on `ggplot2` 3.5.x and 4.0.x

*   **Given**: A user has R >= 4.1.0 and either `ggplot2` 3.5.x or `ggplot2` 4.0.x with `eightdegrees` `0.4.0` installed.
*   **When**: The user builds a `ggplot2` plot with `scale_fill_munro()`, `scale_colour_munro()`, `scale_color_munro()`, `scale_fill_core_range()`, `scale_colour_core_range()`, or `scale_color_core_range()`, including `n = 2` categories and `direction = -1`.
*   **Then**: The plot builds without deprecation warnings or errors; `Munro` with 2 categories maps to `#6F92B2` and `#DC6F14` (reversed to `#DC6F14`, `#6F92B2` when `direction = -1`); requesting more than 6 (`CoreRange`) or 8 (`Munro`) categories emits a warning naming the palette and its maximum length.

### CUJ 2: Configuring `ggplot2` 4.0 Theme Palettes with Bare Palette Functions

*   **Given**: A user wants to apply `eightdegrees` palettes globally or per-plot without adding explicit `scale_*()` calls to every layer.
*   **When**: On `ggplot2 >= 4.0.0`, the user passes bare `munro_pal` or `core_range_pal` to `ggplot2::theme(palette.colour.discrete = munro_pal, palette.fill.discrete = munro_pal)` or `ggplot2::update_theme(...)`; on `ggplot2` 3.5.x, the user uses `scale_*()` or `options(ggplot2.discrete.colour = munro_pal)`.
*   **Then**: Plots render using unnamed hex colours (preserving `munro_pal(2)`'s blue/orange pair instead of failing name-matching against factor levels) with zero version-guarded wrapper functions in `R/`.

### CUJ 3: Interactive Palette Inspection and Edge-Case Inputs

*   **Given**: A user inspects colours directly in R or passes programmatic counts `n` into `core_range_pal(n)` or `munro_pal(n)`.
*   **When**: The user calls `munro_pal()` (default `n`), `munro_pal(0)`, `munro_pal(2)`, or passes invalid input (`-1`, `NA`, `NULL`, `2.5`, `c(1, 2)`, `"a"`).
*   **Then**: `munro_pal()` returns all 8 unnamed hex colours; `munro_pal(0)` returns `character(0)`; `munro_pal(2)` returns `c("#6F92B2", "#DC6F14")`; invalid inputs fail immediately with clear validation errors rather than silent truncation or base-R condition errors.

### CUJ 4: CRAN Submission, Tagging, and `pkgdown` Site Lifecycle

*   **Given**: Local system R and packages are upgraded and GitHub Actions CI is updated.
*   **When**: Maintainer runs `R CMD check --as-cran` locally and in CI (across OSes, R-oldrel/release/devel, and both `ggplot2` 3.5.x and 4.0.x), submits `0.4.0` to CRAN, and receives acceptance.
*   **Then**: All checks pass with 0 errors/warnings/notes; maintainer tags `v0.4.0`, deploys the `0.4.0` `pkgdown` site to `gh-pages` root (`/`), switches GitHub Pages source to `gh-pages`, removes tracked `docs/` from `master`, and bumps `master` to `0.4.0.9000` (so `devtools::install_github("jebbd/eightdegrees")` installs the dev version and `pkgdown` publishes dev docs to `/dev/`).

## Technical Plan (Architecture)

### System Overview and Data Flow

The package separates immutable colour definitions (`R/palettes.R`), base-R selection and validation logic (`R/funcs.R`), and thin `ggplot2` scale adapters (`R/scales.R`). Exporting bare `function(n, direction = 1)` primitives lets one code path serve `scale_*()` wrappers, `ggplot2` 4.0 `theme(palette.*.discrete = ...)`, `ggplot2` 3.5 `options(ggplot2.discrete.* = ...)`, and direct base-R usage without any runtime `ggplot2` version branching in `R/`.

```text
  Named Reference Vectors (R/palettes.R)
    CoreRange (6 hexes)    Munro (8 hexes)
             |                    |
             v                    v
  Exported Palette Primitives (R/funcs.R)
    core_range_pal(n = 6, direction = 1)
    munro_pal(n = 8, direction = 1)
      - Validates scalar integer n >= 0 and direction in {1, -1}
      - n == 0 -> character(0); n > max -> named warning + NA padding
      - Munro n == 2 -> positional c(2L, 5L) (blue + orange)
      - Applies rev() after n-selection when direction == -1
      - Always returns unnamed character vector
             |
             +------------------------------------------+-----------------------------------+
             |                                          |                                   |
             v                                          v                                   v
  ggplot2 Scale Wrappers (R/scales.R)        ggplot2 >= 4.0.0 Theme Palettes     Direct R / ggplot2 3.5.x
    scale_{fill,colour,color}_core_range()     theme(palette.colour.discrete =     munro_pal(3, direction = -1)
    scale_{fill,colour,color}_munro()                munro_pal)                    options(ggplot2.discrete.colour =
      - Validates direction eagerly            update_theme(palette.fill.discrete =        munro_pal)
      - Calls ggplot2::discrete_scale()                     core_range_pal)
        WITHOUT scale_name
```

### Component Design

#### 1. Palette Data Definitions (`R/palettes.R`)

*   Export two named character vectors with punctuation removed from all element names (only letters, spaces, underscores, or dashes allowed):
    *   `CoreRange` (length 6): `Howling Gale` (`#4097C1`), `Amber Ella` (`#CE5E3C`), `Knockmealdown` (`#538A4B`), `Sunburnt Red` (`#BD3440`), `Hurricane` (`#96B9B3`), `Barefoot Bohemian` (`#DF9D42`).
    *   `Munro` (length 8): `Hill of the Serpent` (`#015576`), `Glen of Imaal` (`#6F92B2`), `The Pilgrims Path` (`#9E3776`), `Dusty Rose` (`#DF93A8`), `Fort of the Fianna` (`#DC6F14`), `Golden Grass` (`#E3A428`), `Devils Ladder` (`#C61435`), `The Black Road` (`#333534`).
*   Remove the dead commented-out `BrightCoreRange` definition.
*   Document both vectors under lowercase `@rdname palettes` (replacing `Palettes.Rd` with `palettes.Rd`) with `@format`, `@details` explaining that Eight Degrees Brewing released 6 Munro beers and that `Dusty Rose` and `Golden Grass` are companion tints completing the 8-colour paired palette, a note explaining why `CoreRange`/`Munro` carry beer names (and directing `ggplot2` 4.0 `theme()` users to pass `core_range_pal` / `munro_pal` instead of the named vectors), and verified external URLs (checked via `urlchecker::url_check()`, removing or replacing any URL that returns 403/404/age-gate).

#### 2. Palette Primitives (`R/funcs.R`)

*   Export two bare palette functions with optional `direction = 1` defaulting to forward order so `ggplot2` can invoke them as `f(n)` without a closure:
    *   `core_range_pal(n = length(CoreRange), direction = 1)`
    *   `munro_pal(n = length(Munro), direction = 1)`
*   Add shared internal helpers `.validate_n(n)` and `.validate_direction(direction)`:
    *   `n` must be a single, non-missing, finite, non-negative whole number (`is.numeric(n) && length(n) == 1L && !is.na(n) && is.finite(n) && n >= 0 && n == as.integer(n)`). Invalid values throw a clear error naming the argument and requirement.
    *   `direction` must be a single non-missing numeric value equal to `1` or `-1` (matching `ggplot2::scale_colour_brewer()` / `scale_colour_viridis_d()`). Invalid values throw a clear error.
*   Selection and return rules:
    *   `n == 0`: return `character(0)` (matching `scales`/`ggplot2` empty-scale convention).
    *   `n > length(pal)`: emit a warning naming the palette (`CoreRange` or `Munro`), requested `n`, and maximum available colours (replacing the leaked `"manual scale"` message), and return `unname(pal[seq_len(n)])` (trailing `NA_character_`).
    *   `munro_pal()` at `n == 2`: index by structural positions `c(2L, 5L)` (`#6F92B2`, `#DC6F14`) instead of hardcoded element names, eliminating silent `NA` breaks on rename.
    *   `direction == -1`: apply `rev()` *after* selecting `n` colours so `munro_pal(2, direction = -1)` returns `c("#DC6F14", "#6F92B2")` (preserving the colourblind-safe pair in reverse order).
    *   Always strip names with `unname()`.
*   Document under `@rdname palette_functions` with `@param n`, `@param direction`, `@return` (`A character vector of hexadecimal colour codes.`), `@details` explicitly calling out the `munro_pal(2)` colourblind-safe blue/orange selection, and runnable `@examples`.

#### 3. `ggplot2` Discrete Scale Wrappers (`R/scales.R`)

*   Export six scale functions (UK and US spelling aliases):
    *   `scale_fill_core_range(direction = 1, aesthetics = "fill", ...)`
    *   `scale_colour_core_range(direction = 1, aesthetics = "colour", ...)`
    *   `scale_color_core_range <- scale_colour_core_range`
    *   `scale_fill_munro(direction = 1, aesthetics = "fill", ...)`
    *   `scale_colour_munro(direction = 1, aesthetics = "colour", ...)`
    *   `scale_color_munro <- scale_colour_munro`
*   Route the four constructors through one internal helper `.eightdegrees_discrete_scale(aesthetics, pal_fn, direction, ...)`:
    *   Calls `.validate_direction(direction)` eagerly at scale construction time so invalid `direction` fails immediately rather than at plot build time.
    *   Builds `palette <- if (direction == 1) pal_fn else function(n) pal_fn(n, direction = -1)`.
    *   Calls `ggplot2::discrete_scale(aesthetics = aesthetics, palette = palette, ...)` with **no `scale_name` argument**.
    *   Making `aesthetics` an explicit formal parameter with default `"fill"` or `"colour"` prevents formal-argument collisions when callers override `aesthetics` (e.g., `c("colour", "fill")`).
*   Documentation in `R/scales.R`: single shared roxygen block (`@rdname scales`), markdown link `[ggplot2::discrete_scale()]` (fixing the swapped `\href` and duplicate `@param ...` tags), explicit `@return` (`A discrete ggplot2 scale object.`), and inline `@examples` (removing `inst/examples/examples.R`).

#### 4. Package Metadata, Documentation, and Homepage (`DESCRIPTION`, `R/eightdegrees-package.R`, `README.Rmd`, `NEWS.md`)

*   `DESCRIPTION`:
    *   `Version: 0.4.0` (bumped to `0.4.0.9000` on `master` only after CRAN acceptance).
    *   `Authors@R: person("David", "Jebb", email = "jebbdaithi@gmail.com", role = c("aut", "cre"))`.
    *   `Description`: full-sentence CRAN-compliant prose fixing `"paletttes"` and single-quoting `'ggplot2'`, with consistent `"Eight Degrees Brewing"` naming.
    *   `Depends: R (>= 4.1.0)`.
    *   `Imports: ggplot2 (>= 3.5.0)`.
    *   `Suggests: testthat (>= 3.0.0)` (dropping `dplyr`, `colorBlindness`, `knitr`, `rmarkdown`, and `VignetteBuilder: knitr`).
    *   `License: CC0` (with `LICENSE.md` kept in `.Rbuildignore`).
    *   Remove `LazyData: true`.
    *   Add `URL: https://github.com/jebbd/eightdegrees, https://jebbd.github.io/eightdegrees/`, `BugReports: https://github.com/jebbd/eightdegrees/issues`, `Language: en-GB`, `Config/testthat/edition: 3`, and `Roxygen: list(markdown = TRUE)`.
*   Add `R/eightdegrees-package.R` with `"_PACKAGE"` so `?eightdegrees` exists.
*   Add `NEWS.md` documenting all `0.4.0` changes, explicitly listing the breaking element-name changes (`Hurricaine` -> `Hurricane`, `Fort of na Fianna` -> `Fort of the Fianna`, `Devil's Ladder` -> `Devils Ladder`, `Missing Pink Value` -> `Dusty Rose`, `Missing Yellow Value` -> `Golden Grass`) and `n == 0` return-value change.
*   Add `cran-comments.md` (and `^cran-comments\.md$` in `.Rbuildignore`).
*   Remove `vignettes/`, `index.Rmd`, `index.md`, `inst/examples/`, and `inst/pngs/`. Move hex sticker (`logo.png`) and knitted README figures to `man/figures/`.
*   Rebuild `README.Rmd` with `eval = TRUE` using only base R, `|>`, `ggplot2`, and `colorspace` (`deutan()`, `protan()`, `desaturate()` — already installed transitively via `ggplot2` -> `scales` -> `munsell` -> `colorspace`):
    *   Fix badges: CRAN status badge (or R-CMD-check badge at `/actions/workflows/R-CMD-check.yaml/badge.svg`), CC0 badge pointing to `https://creativecommons.org/publicdomain/zero/1.0/`, lifecycle badge pointing to `https://lifecycle.r-lib.org/articles/stages.html#stable`, remove hardcoded `0.3.1` badge.
    *   Include both CRAN (`install.packages("eightdegrees")`) and GitHub dev (`devtools::install_github("jebbd/eightdegrees")`) installation instructions.
    *   Show `scale_*()` usage, `ggplot2 >= 4.0.0` `theme(palette.colour.discrete = munro_pal)` usage (using `guide = "none"` where hiding legends), CVD swatch comparisons for both full palettes and the 2-colour colourblind-safe pair, and the Eight Degrees Brewing non-affiliation disclaimer.

#### 5. Testing Strategy (`tests/testthat/`)

*   Migrate to `testthat` edition 3 and replace duplicated test filenames (`test-test-return.R`, `test-test-warnings.R`, `test-n_gt_0.R`) with clean topic files (`test-palettes.R`, `test-scales.R`):
    *   **Palette vector & function tests (`test-palettes.R`):** Verify exact lengths, hex regex validity (`^#[0-9A-F]{6}$`), punctuation-free element names, `n = 0` returning `character(0)`, `n = 1..max`, default `n`, `munro_pal(2)` returning `c("#6F92B2", "#DC6F14")`, `direction = -1` reversing post-selection (`munro_pal(2, direction = -1)` -> `c("#DC6F14", "#6F92B2")`), unnamed outputs, overflow warnings naming the palette, and strict validation errors for `n` (`-1`, `NA`, `NULL`, `Inf`, `2.5`, `c(1, 2)`, `"a"`) and `direction` (`0`, `2`, `NA`, `"1"`).
    *   **`ggplot2` scale integration tests (`test-scales.R`):** Build actual plots with `ggplot2::ggplot_build()` and assert rendered `layer_data()` colour/fill hex values across all 6 exported `scale_*()` functions (`colour`, `color`, `fill`), `n = 2` on `Munro`, `direction = 1` and `-1`, eager validation of invalid `direction`, and `aesthetics` override.
    *   **Guarded `ggplot2 >= 4.0.0` theme integration test (`test-scales.R`):** Guarded with `skip_if(utils::packageVersion("ggplot2") < "4.0.0")`, verify `ggplot(...) + theme(palette.colour.discrete = munro_pal, palette.fill.discrete = core_range_pal)` renders expected unnamed hex values (including `n = 2` blue/orange for `Munro`).

#### 6. CI, `pkgdown`, and Release Lifecycle

*   **`.github/workflows/R-CMD-check.yaml`:** Upgrade to `actions/checkout@v4` and `r-lib/actions/*@v2` (`setup-r`, `setup-r-dependencies`, `check-r-package`) with `error-on: note`, running:
    *   `ubuntu-latest` (`release`, `devel`, `oldrel-1`), `macos-latest` (`release`), `windows-latest` (`release`) against current CRAN `ggplot2` (4.0.x).
    *   One explicit `ubuntu-latest` (`release`) matrix entry installing `ggplot2` `3.5.x` (e.g., via Posit Package Manager snapshot or `pak::pkg_install("ggplot2@3.5.2")`) so `3.5.x` compatibility is continuously verified alongside `4.0.x`.
*   **`_pkgdown.yml` and `.github/workflows/pkgdown.yaml`:** Configure Bootstrap 5 (`template: { bootstrap: 5 }`), `url: https://jebbd.github.io/eightdegrees`, `development: { mode: auto }`, and explicit `reference:` grouping (Palettes, Palette functions, Scales). Deploy via `r-lib/actions/setup-r@v2` + `pkgdown::deploy_to_branch()` to `gh-pages` (`permissions: contents: write`) on pushes to `master` and published releases.
*   **Release and `gh-pages` Cutover Sequence:**
    1. Upgrade local system R and dev packages (not Docker).
    2. Implement code, docs, tests, `_pkgdown.yml`, and CI on feature branch -> merge to `master` at `0.4.0` once all CI checks (including `ggplot2` 3.5.x, 4.0.x, and `urlchecker`) pass with 0/0/0.
    3. Run Win-builder / macOS-builder checks and submit `0.4.0` to CRAN.
    4. **After CRAN acceptance:** push git tag `v0.4.0` and create GitHub Release (triggering `pkgdown` deploy of `0.4.0` to `gh-pages` root `/`).
    5. Verify `gh-pages` root `/` renders properly, switch GitHub Pages source from `master /docs` to `gh-pages /(root)`, then remove tracked `docs/` from `master`, add `docs/` to `.gitignore`, and bump `master` to `0.4.0.9000` (so `pkgdown` publishes dev docs to `/dev/` and `devtools::install_github("jebbd/eightdegrees")` installs the dev version).

## Alternatives Considered

### Alternative A: Runtime `packageVersion("ggplot2")` Branching for R >= 3.6 and `ggplot2 < 3.5.0`

*   **Pros**: Preserves compatibility with legacy R 3.6–4.0 environments running `ggplot2 < 3.5.0`.
*   **Cons**: Requires conditional `scale_name` branching inside every scale wrapper, prevents using the native R 4.1 pipe `|>`, and leaves an untested legacy code path on CRAN (where `ggplot2` 4.0.x already requires `R >= 4.1`).
*   **Reason for Rejection**: Rejected by author: cleanly targeting `R (>= 4.1.0)` and `ggplot2 (>= 3.5.0)` enables `|>` and eliminates untested legacy compatibility branches.

### Alternative B: Raising `Imports` Floor to `ggplot2 (>= 4.0.0)` with Unguarded Theme-Setting Helpers

*   **Pros**: Removes the need for a `ggplot2` 3.5.x CI job and allows shipping unguarded one-call theme helpers setting `palette.colour.discrete` and `palette.fill.discrete`.
*   **Cons**: Prevents installation on any R environment pinned to `ggplot2` 3.5.x (pre-S7 snapshots) even though all discrete scale functions work identically on `3.5.0+`.
*   **Reason for Rejection**: Rejected by author: `ggplot2 >= 4.0.0` is only necessary for custom theme-setting helpers, which are unnecessary when bare `munro_pal` / `core_range_pal` already plug directly into `ggplot2::theme()`.

### Alternative C: Keeping `ggplot2 (>= 3.5.0)` with Runtime-Guarded `ggplot2 >= 4.0.0` Theme-Setting Helpers

*   **Pros**: Preserves `ggplot2` 3.5.x installability while offering one-call theme helpers on `ggplot2 >= 4.0.0`.
*   **Cons**: Ships exported functions in `NAMESPACE` that error at runtime on the package's own declared minimum `ggplot2` version, adding runtime version guards and confusing `3.5.x` users.
*   **Reason for Rejection**: Rejected by author: dropping theme-setting helpers keeps `R/` free of runtime version guards while keeping `ggplot2 (>= 3.5.0)` installable and `ggplot2 >= 4.0.0` theme palettes usable directly via bare `*_pal` functions.

### Alternative D: Closure-Returning Palette Factories (`pal_munro()(n)`)

*   **Pros**: Matches `scales::pal_*()` factory signatures where configuration arguments live on the outer factory.
*   **Cons**: Adds double-call closure syntax (`pal_munro()(3)`) that is awkward for direct interactive use and easy to confuse with the character vectors `Munro` / `CoreRange`.
*   **Reason for Rejection**: Rejected by author: exporting bare `munro_pal(n = length(Munro), direction = 1)` and `core_range_pal(n = length(CoreRange), direction = 1)` avoids closure indirection while remaining directly callable as `function(n)` by `ggplot2`.

### Alternative E: Putting `direction = 1` on `scale_*()` Only (Strict 1-Arg `*_pal(n)`)

*   **Pros**: Keeps `munro_pal(n)` and `core_range_pal(n)` strictly single-argument.
*   **Cons**: Duplicates reversal handling inside `R/scales.R` and creates an API asymmetry where `scale_fill_munro(direction = -1)` works but `munro_pal(3, direction = -1)` fails.
*   **Reason for Rejection**: Rejected by author: placing `direction = 1` on both `*_pal()` and `scale_*()` keeps reversal logic in one place while remaining safe for `ggplot2` to invoke as `f(n)` via the default argument.

### Alternative F: Boolean `reversed = FALSE` on `scale_*()`

*   **Pros**: Familiar boolean flag name outside `ggplot2`.
*   **Cons**: Clashes with `ggplot2` conventions, where scales use `direction = 1` / `-1` (`scale_colour_brewer()`, `scale_colour_viridis_d()`) and `reverse = TRUE` is reserved for legend guides (`guide_legend(reverse = TRUE)`).
*   **Reason for Rejection**: Rejected by author: sticking to `direction = 1` / `-1` matches `ggplot2` scale conventions.

### Alternative G: Shrinking `Munro` from 8 Colours to 6 Colours

*   **Pros**: Matches the 6 beers Eight Degrees Brewing actually released in the Irish Munro Series.
*   **Cons**: Breaks the 8-colour paired palette structure and any user plots relying on 7–8 discrete colours.
*   **Reason for Rejection**: Rejected by author: preserve the 8-colour paired palette and replace the two placeholder names with transparent colour-dictionary names (`Dusty Rose` and `Golden Grass`) documented as unbrewed companion tints.

### Alternative H: Keeping an R Markdown Vignette (with `colorBlindness` or `colorspace`)

*   **Pros**: Ships an offline article accessible via `browseVignettes("eightdegrees")`.
*   **Cons**: Duplicates `README.md`, requires `knitr`, `rmarkdown`, and `VignetteBuilder` in `DESCRIPTION`, and (with `colorBlindness`) pulls an unmaintained 2021 dependency tree (`cowplot`, `gridGraphics`, `colorspace`) at risk under `ggplot2` 4.0 S7.
*   **Reason for Rejection**: Rejected by author: remove the vignette and `colorBlindness`, and generate CVD swatch visuals in `README.Rmd` using `colorspace` (already pulled transitively by `ggplot2`).

### Alternative I: Skipping CRAN in Favour of `paletteer` or R-universe

*   **Pros**: Avoids recurring CRAN policy checks and archival deadlines for a 14-hex palette package.
*   **Cons**: Does not meet the author's objective of publishing `eightdegrees` directly on CRAN for standard `install.packages("eightdegrees")` access.
*   **Reason for Rejection**: Rejected by author: direct CRAN submission for `0.4.0` is an explicit goal; downstream `paletteer` registration can follow afterward.

### Alternative J: Adding Continuous/Interpolated Scales (`scale_*_c()`) or Custom `theme_eightdegrees()`

*   **Pros**: Expands visible feature count.
*   **Cons**: Linear interpolation across qualitative hues produces misleading non-monotonic gradients, and full custom themes carry unnecessary `ggplot2` 4.0 S7 maintenance surface.
*   **Reason for Rejection**: Rejected during design review and kept out of scope by author: both palettes are qualitative discrete palettes and `ggplot2` 4.0 already applies palettes to any theme via `theme(palette.*.discrete = ...)`.

### Alternative K: Moving `CoreRange` and `Munro` into `data/*.rda` to Keep `LazyData: true`

*   **Pros**: Satisfies `LazyData: true` by adding a `data/` directory.
*   **Cons**: Changes object loading mechanics from direct `NAMESPACE` exports to lazy datasets and requires maintaining binary `.rda` generation scripts for 14 static hex strings.
*   **Reason for Rejection**: Rejected during design review: removing `LazyData: true` fixes the `--as-cran` check cleanly while preserving existing `NAMESPACE` export behaviour.

### Alternative L: Docker-Based Local R Development Toolchain

*   **Pros**: Isolates modern R from the host's R 4.0.1 install.
*   **Cons**: Adds container setup overhead when the host system R and packages are already overdue for an upgrade.
*   **Reason for Rejection**: Rejected by author: upgrade system R and local packages directly on macOS.

--------------------------------------------------------------------------------

## Non-Functional Requirements

*   **Tarball and Dependency Footprint**: Keep `Imports` restricted to `ggplot2 (>= 3.5.0)` and `Suggests` restricted to `testthat (>= 3.0.0)`. Moving README images from `inst/pngs/` to `man/figures/` and removing `vignettes/` and `inst/examples/` prevents shipping unnecessary static assets inside installed package libraries.
*   **Backward Compatibility**: Fixing palette element names (`Hurricaine` -> `Hurricane`, `Fort of na Fianna` -> `Fort of the Fianna`, `Devil's Ladder` -> `Devils Ladder`, `Missing Pink Value` -> `Dusty Rose`, `Missing Yellow Value` -> `Golden Grass`) and changing `n == 0` from error to `character(0)` are intentional breaking changes documented in `NEWS.md` for `0.4.0`.
*   **Rollout and Rollback**:
    *   *CRAN rejection rollback:* Do not push git tag `v0.4.0` or bump `master` to `0.4.0.9000` until CRAN confirms acceptance. If CRAN requests edits, commit fixes directly on the release branch/commit and re-submit `0.4.0` without rewriting tags or burning version numbers.
    *   *`pkgdown` cutover rollback:* Deploy `0.4.0` to `gh-pages` root `/` and verify live rendering *before* switching GitHub Pages source and *before* deleting tracked `docs/` from `master`. If the `gh-pages` build fails, GitHub Pages can be switched back to the pre-deletion `master` commit immediately.

### Future Improvements

*   **`paletteer` registration**: After `0.4.0` is accepted on CRAN, submit a pull request to register `eightdegrees` palettes in the `paletteer` registry.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

### Prerequisite: Local Toolchain Upgrade

Before modifying any repository files, upgrade macOS system R (from `4.0.1` to current R release, without Docker) and install/update local development packages: `ggplot2` (4.0.x), `devtools`, `roxygen2`, `testthat` (>= 3.0.0), `rcmdcheck`, `urlchecker`, `pkgdown` (>= 2.1.0), `knitr`, `rmarkdown`, and `colorspace`.

### Target Files to Create, Modify, or Delete

#### 1. `DESCRIPTION` (Modify)

*   **Type / Scope**: Package metadata and dependencies.
*   **Proposed Changes**: Set `Version: 0.4.0` (bump to `0.4.0.9000` on `master` only after CRAN acceptance); update `Title` to `Eight Degrees Brewing Colour Palettes`; replace `Author`/`Maintainer` with `Authors@R: person("David", "Jebb", email = "jebbdaithi@gmail.com", role = c("aut", "cre"))`; rewrite `Description` as full-sentence CRAN-compliant prose fixing `"paletttes"`, single-quoting `'ggplot2'`, and using `"Eight Degrees Brewing"` consistently; add `Depends: R (>= 4.1.0)`; pin `Imports: ggplot2 (>= 3.5.0)`; reduce `Suggests` to `testthat (>= 3.0.0)` (dropping `dplyr`, `colorBlindness`, `knitr`, `rmarkdown`); remove `LazyData: true` and `VignetteBuilder: knitr`; keep `License: CC0`; add `URL: https://github.com/jebbd/eightdegrees, https://jebbd.github.io/eightdegrees/`, `BugReports: https://github.com/jebbd/eightdegrees/issues`, `Language: en-GB`, `Config/testthat/edition: 3`, and `Roxygen: list(markdown = TRUE)`.

#### 2. `NAMESPACE` (Modify — generated via `roxygen2::roxygenise()`)

*   **Type / Scope**: Package exports and imports.
*   **Proposed Changes**: Regenerate via `roxygen2` to export 10 symbols (`CoreRange`, `Munro`, `core_range_pal`, `munro_pal`, `scale_color_core_range`, `scale_color_munro`, `scale_colour_core_range`, `scale_colour_munro`, `scale_fill_core_range`, `scale_fill_munro`).

#### 3. `.Rbuildignore` (Modify)

*   **Type / Scope**: Build exclusion regexes.
*   **Proposed Changes**: Anchor `^README\.Rmd$`; add `^agy$`, `^cran-comments\.md$`, `^README\.html$`, and `^README_files$`; keep `^.*\.Rproj$`, `^\.Rproj\.user$`, `^LICENSE\.md$`, `^\.github$`, `^_pkgdown\.yml$`, `^docs$`, and `^pkgdown$`; remove obsolete `^index\.R*md$`, `^doc$`, and `^Meta$` rules.

#### 4. `.gitignore` (Modify)

*   **Type / Scope**: Git ignore rules.
*   **Proposed Changes**: Add `*.tar.gz`, `*.Rcheck/`, and `README.html` immediately; add `docs/` in the post-CRAN cutover commit when tracked `docs/` is removed from `master`.

#### 5. `.DS_Store` (Delete / Untrack)

*   **Type / Scope**: Tracked macOS metadata file.
*   **Proposed Changes**: Remove from git index (`git rm --cached .DS_Store`) so macOS Finder metadata is excluded from git history and CRAN tarballs.

#### 6. `R/eightdegrees-package.R` (Create)

*   **Type / Scope**: Package-level roxygen documentation.
*   **Proposed Changes**: Add standard `"_PACKAGE"` documentation block so `?eightdegrees` exists with package overview and links to palettes and scales.

#### 7. `R/palettes.R` (Modify)

*   **Type / Scope**: Exported palette vectors and roxygen documentation.
*   **Proposed Changes**: Update `CoreRange` (6 elements: `Howling Gale`, `Amber Ella`, `Knockmealdown`, `Sunburnt Red`, `Hurricane`, `Barefoot Bohemian`) and `Munro` (8 elements: `Hill of the Serpent`, `Glen of Imaal`, `The Pilgrims Path`, `Dusty Rose`, `Fort of the Fianna`, `Golden Grass`, `Devils Ladder`, `The Black Road`) with unchanged hex values; delete the commented-out `BrightCoreRange` block; update roxygen to `@rdname palettes` with `@format`, `@return`, `@details` explaining the 6 brewed Munro beers vs. 2 companion tints (`Dusty Rose`, `Golden Grass`) and instructing `ggplot2 >= 4.0.0` `theme()` users to pass `core_range_pal` / `munro_pal` instead of named vectors; verify or remove external `eightdegrees.ie` links if `urlchecker::url_check()` reports 403/404/age-gate.

#### 8. `R/funcs.R` (Modify)

*   **Type / Scope**: Exported palette primitives and argument validators.
*   **Proposed Changes**: Export `core_range_pal(n = length(CoreRange), direction = 1)` and `munro_pal(n = length(Munro), direction = 1)` under `@rdname palette_functions`; add internal `.validate_n(n)` (require single finite non-negative integer; clear error on `NA`, `NULL`, `Inf`, `< 0`, length > 1, non-integer, or non-numeric) and `.validate_direction(direction)` (require single numeric `1` or `-1`); return `character(0)` for `n == 0`; emit a palette-named warning (`CoreRange` or `Munro` with requested `n` and max length) on overflow while returning `unname(pal[seq_len(n)])`; index `munro_pal(2)` positionally via `c(2L, 5L)` instead of string names; apply `rev()` after selecting `n` colours when `direction == -1`; always return `unname()`d hex vectors; document `@param n`, `@param direction`, `@return`, `@details` (documenting `munro_pal(2)` colourblind-safe blue/orange selection and post-selection reversal), and runnable `@examples`.

#### 9. `R/scales.R` (Modify)

*   **Type / Scope**: Exported `ggplot2` discrete colour/fill scale wrappers.
*   **Proposed Changes**: Add internal `.eightdegrees_discrete_scale(aesthetics, pal_fn, direction, ...)` that validates `direction` eagerly via `.validate_direction(direction)`, constructs `palette` (`pal_fn` when `direction == 1` else a wrapper calling `pal_fn(n, direction = -1)`), and calls `ggplot2::discrete_scale(aesthetics = aesthetics, palette = palette, ...)` without `scale_name`; update all six exported scale functions (`scale_fill_core_range`, `scale_colour_core_range`, `scale_color_core_range`, `scale_fill_munro`, `scale_colour_munro`, `scale_color_munro`) to accept `(direction = 1, aesthetics = "fill"|"colour", ...)`; consolidate documentation into one clean `@rdname scales` block with `[ggplot2::discrete_scale()]` (fixing the swapped `\href` and repeated `@param ...` tags), explicit `@return`, and inline `@examples`.

#### 10. `man/Palettes.Rd` (Delete) and `man/palettes.Rd` (Create — generated)

*   **Type / Scope**: Rd documentation.
*   **Proposed Changes**: Remove `man/Palettes.Rd` from git first (avoiding case-insensitive macOS filesystem collisions), then regenerate lowercase `man/palettes.Rd` via `roxygen2::roxygenise()`.

#### 11. `man/functions.Rd` (Delete) and `man/palette_functions.Rd` (Create — generated)

*   **Type / Scope**: Rd documentation.
*   **Proposed Changes**: Delete legacy `man/functions.Rd` (which documented unexported functions without `\value{}`) and generate `man/palette_functions.Rd` via `roxygen2::roxygenise()`.

#### 12. `man/scales.Rd` (Modify — generated)

*   **Type / Scope**: Rd documentation.
*   **Proposed Changes**: Regenerate via `roxygen2::roxygenise()` with updated signatures (`direction`, `aesthetics`, `...`), fixed `[ggplot2::discrete_scale()]` cross-reference, `\value{}`, and inline `\examples{}`.

#### 13. `man/eightdegrees-package.Rd` (Create — generated)

*   **Type / Scope**: Package help page.
*   **Proposed Changes**: Generated from `R/eightdegrees-package.R` via `roxygen2::roxygenise()`.

#### 14. `tests/testthat.R` (Modify)

*   **Type / Scope**: `testthat` entrypoint.
*   **Proposed Changes**: Confirm standard `testthat` edition 3 runner (`library(testthat); library(eightdegrees); test_check("eightdegrees")`).

#### 15. `tests/testthat/test-n_gt_0.R`, `tests/testthat/test-test-return.R`, `tests/testthat/test-test-warnings.R` (Delete)

*   **Type / Scope**: Legacy unit tests.
*   **Proposed Changes**: Delete files with doubled prefixes, duplicate `test_that()` titles, and legacy `"manual scale"` / `n == 0` error assertions; replaced by `test-palettes.R` and `test-scales.R`.

#### 16. `tests/testthat/test-palettes.R` (Create)

*   **Type / Scope**: Unit tests for palette vectors and exported palette functions.
*   **Proposed Changes**: Assert exact lengths (`6` and `8`), valid 6-digit hex strings (`^#[0-9A-F]{6}$`), absence of disallowed punctuation in element names, `n == 0` returning `character(0)`, default `n` returning full unnamed palettes, `n = 1..max`, `munro_pal(2)` returning `c("#6F92B2", "#DC6F14")`, `direction = -1` reversing post-selection (`munro_pal(2, direction = -1)` -> `c("#DC6F14", "#6F92B2")`), unnamed outputs, palette-named overflow warnings with trailing `NA`s, and error handling for invalid `n` (`-1`, `NA`, `NULL`, `Inf`, `2.5`, `c(1, 2)`, `"a"`) and invalid `direction` (`0`, `2`, `NA`, `"1"`).

#### 17. `tests/testthat/test-scales.R` (Create)

*   **Type / Scope**: Integration tests against `ggplot2::ggplot_build()`.
*   **Proposed Changes**: Build `ggplot2` plots using `data.frame()` and `|>` and inspect `ggplot2::layer_data(ggplot2::ggplot_build(p))` across all six exported `scale_*()` functions (`fill`, `colour`, `color` for `CoreRange` and `Munro`), `Munro` at `n = 2`, `direction = 1` and `-1`, eager error on invalid `direction`, and `aesthetics` override; add a `skip_if(utils::packageVersion("ggplot2") < "4.0.0")`-guarded test verifying `ggplot(...) + theme(palette.colour.discrete = munro_pal, palette.fill.discrete = core_range_pal)` renders expected unnamed hex values (including `n = 2` blue/orange for `Munro`).

#### 18. `man/figures/logo.png` and `man/figures/README-*.png` (Create)

*   **Type / Scope**: Package logo and knitted README figures.
*   **Proposed Changes**: Copy `inst/pngs/hex_sticker.png` to `man/figures/logo.png` (standard `pkgdown` logo discovery path) and generate `man/figures/README-*.png` by knitting `README.Rmd`.

#### 19. `README.Rmd` and `README.md` (Modify)

*   **Type / Scope**: Primary GitHub and `pkgdown` homepage.
*   **Proposed Changes**: Rewrite `README.Rmd` with `eval = TRUE` chunks using only base R, `|>`, `ggplot2`, and `colorspace` (`deutan()`, `protan()`, `desaturate()`), setting `fig.path = "man/figures/README-"` and using `guide = "none"`; fix badges (R-CMD-check workflow URL, CC0 link to `https://creativecommons.org/publicdomain/zero/1.0/`, lifecycle link to `https://lifecycle.r-lib.org/articles/stages.html#stable`, remove hardcoded `0.3.1` version badge); drop `emo`, `colorblindr`, `tidyverse`, `ggridges`, and `patchwork`; show CRAN + GitHub dev installation, `scale_*()` usage, `ggplot2 >= 4.0.0` `theme(palette.colour.discrete = munro_pal)` usage, CVD swatch comparisons for both full palettes and the 2-colour pair, and the Eight Degrees Brewing non-affiliation disclaimer; knit `README.md` via `devtools::build_readme()`.

#### 20. `NEWS.md` (Create)

*   **Type / Scope**: User-facing changelog and `pkgdown` Changelog source.
*   **Proposed Changes**: Document `eightdegrees 0.4.0` changes: breaking element renames (`Hurricaine` -> `Hurricane`, `Fort of na Fianna` -> `Fort of the Fianna`, `Devil's Ladder` -> `Devils Ladder`, `Missing Pink Value` -> `Dusty Rose`, `Missing Yellow Value` -> `Golden Grass`), `n == 0` returning `character(0)`, `R (>= 4.1.0)` and `ggplot2 (>= 3.5.0)` floors, removal of `scale_name`, exported `core_range_pal()`/`munro_pal()`, `direction` argument, and vignette removal.

#### 21. `cran-comments.md` (Create)

*   **Type / Scope**: CRAN submission notes (ignored in `.Rbuildignore`).
*   **Proposed Changes**: Record initial CRAN submission (`0.4.0`), checked environments (local macOS, GitHub Actions Linux/macOS/Windows across oldrel/release/devel, Win-builder, macOS-builder), and confirmation of 0 errors, 0 warnings, and 0 notes.

#### 22. `index.Rmd` and `index.md` (Delete)

*   **Type / Scope**: Duplicated `pkgdown` homepage.
*   **Proposed Changes**: Delete both files so `README.md` is the single source of truth for GitHub and `pkgdown`.

#### 23. `vignettes/eightdegrees.Rmd` and `vignettes/.gitignore` (Delete)

*   **Type / Scope**: Redundant vignette directory.
*   **Proposed Changes**: Delete the vignette and its `.gitignore`, removing `dplyr`, `colorBlindness`, `knitr`, and `rmarkdown` from CRAN check dependencies.

#### 24. `inst/examples/examples.R` (Delete)

*   **Type / Scope**: Standalone example script.
*   **Proposed Changes**: Delete after inlining runnable examples into `@examples` in `R/scales.R`.

#### 25. `inst/pngs/colorblind_grid.png`, `inst/pngs/core_range.png`, `inst/pngs/hex_sticker.png`, `inst/pngs/logo.svg`, `inst/pngs/munro.png` (Delete)

*   **Type / Scope**: Static images previously shipped inside installed package tarballs.
*   **Proposed Changes**: Delete all files under `inst/pngs/` once `man/figures/logo.png` and knitted `man/figures/README-*.png` are in place.

#### 26. `_pkgdown.yml` (Modify)

*   **Type / Scope**: `pkgdown` site configuration.
*   **Proposed Changes**: Populate currently empty file with `url: https://jebbd.github.io/eightdegrees`, Bootstrap 5 template (`template: { bootstrap: 5 }`), `development: { mode: auto }`, and explicit `reference:` sections grouping `Palettes`, `Palette functions`, and `Scales`.

#### 27. `.github/workflows/R-CMD-check.yaml` (Modify)

*   **Type / Scope**: Continuous integration workflow.
*   **Proposed Changes**: Replace retired `ubuntu-20.04` / v1-v2 actions with `actions/checkout@v4` and `r-lib/actions/*@v2` (`setup-r`, `setup-r-dependencies`, `check-r-package`) using `error-on: note`; configure matrix for `ubuntu-latest` (`release`, `devel`, `oldrel-1`), `macos-latest` (`release`), `windows-latest` (`release`), plus one `ubuntu-latest` (`release`) job installing `ggplot2` `3.5.x` (e.g., `ggplot2@3.5.2`) to verify dual 3.5.x / 4.0.x compatibility.

#### 28. `.github/workflows/pkgdown.yaml` (Create)

*   **Type / Scope**: Automated `pkgdown` deployment workflow.
*   **Proposed Changes**: Add `r-lib/actions/v2` `pkgdown` workflow with `permissions: contents: write`, triggered on pushes to `master` and published GitHub releases, deploying to the `gh-pages` branch via `pkgdown::deploy_to_branch()`.

#### 29. `docs/*` (Delete from `master` — Post-CRAN Cutover Step Only)

*   **Type / Scope**: Legacy committed `pkgdown 1.6.1` site output (28 tracked files under `docs/`).
*   **Proposed Changes**: Do **not** delete until CRAN accepts `0.4.0`, `v0.4.0` is tagged/released, `pkgdown.yaml` deploys `0.4.0` cleanly to `gh-pages` root `/`, and GitHub Pages source is switched to `gh-pages /(root)`. Then remove `docs/` from `master`, add `docs/` to `.gitignore`, and bump `DESCRIPTION` on `master` to `0.4.0.9000`.

### Verification Plan

*   **Documentation & URL Checks**: Run `roxygen2::roxygenise()`, `devtools::build_readme()`, and `urlchecker::url_check()` locally on upgraded system R with zero warnings or broken links.
*   **Unit & Integration Tests**: Run `devtools::test()` on both `ggplot2` 4.0.x (local + CI) and `ggplot2` 3.5.x (CI), confirming 100% pass rate across `test-palettes.R` and `test-scales.R` (with the 4.0 theme test passing on 4.0.x and skipping cleanly on 3.5.x).
*   **CRAN Compliance Check**: Run `rcmdcheck::rcmdcheck(args = c("--no-manual", "--as-cran"), error_on = "note")` locally and via `.github/workflows/R-CMD-check.yaml` across Linux (`oldrel-1`, `release`, `devel`, and `ggplot2` 3.5.x), macOS (`release`), and Windows (`release`), plus `devtools::check_win_devel()`, `devtools::check_win_release()`, and `devtools::check_mac_release()` — all must return 0 errors, 0 warnings, and 0 notes.
*   **Release, Dev Install, and Site Verification (Post-CRAN Acceptance)**:
    1. Tag `v0.4.0` and publish GitHub Release; verify `pkgdown.yaml` deploys `0.4.0` to `gh-pages` root `/` and switch GitHub Pages source to `gh-pages`.
    2. Delete `docs/` from `master`, add `docs/` to `.gitignore`, bump `DESCRIPTION` to `0.4.0.9000`, and confirm `pkgdown.yaml` publishes dev docs to `/dev/` without overwriting `/`.
    3. Verify `devtools::install_github("jebbd/eightdegrees")` installs `0.4.0.9000` cleanly from `master`.

--------------------------------------------------------------------------------

<!-- Provenance: Indicates initial structural drafting via EGM. -->

*Drafted with EGM*
