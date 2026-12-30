# AGENTS.md — `eightdegrees` Working Rules & Architecture Guide

This file defines collaboration rules, key architectural decisions, and the release workflow for agents and contributors working on `eightdegrees`. Full specifications live in [agy/docs/designs/modernize_eightdegrees_cran_0_4_0.md](agy/docs/designs/modernize_eightdegrees_cran_0_4_0.md).

---

## 1. Git & Subagent Workflow Rules

* **Atomic commits:** Keep every commit small, self-contained, and focused on a single logical change with a clear commit message. Only group generated outputs (`NAMESPACE`, `man/*.Rd`, knitted `README.md`) with the source changes that produced them.
* **Parallel subagents via branches & PRs:** When an implementation plan contains independent tasks that can run in parallel, assign them to subagents working on separate git branches created off `agy/upgrades`, and raise PRs to merge those branches back into `agy/upgrades`. PRs are human approved only before merging to the parent branch - no exceptions.
* **Respect phase ordering:** Do not parallelize tasks that depend on upstream API/export changes (for example, `R/*.R` exports and `roxygen2::roxygenise()` must land before tests or `devtools::build_readme()` depend on them).
* **Code style:** Enforce the [tidyverse style guide](https://style.tidyverse.org/) throughout the repo using `styler::style_pkg()` and `lintr::lint_package()` (0 lints required; enforced in `.github/workflows/lint.yaml`). `CoreRange` and `Munro` intentionally retain `CamelCase` with `# nolint: object_name_linter.` exemptions.
* **CRAN build hygiene:** Keep `^AGENTS\.md$`, `^agy$`, `^\.DS_Store$`, `^\.lintr$`, and `^cran-comments\.md$` in `.Rbuildignore` so non-package files never trigger `R CMD check --as-cran` NOTEs or ship in CRAN tarballs.
* **Local toolchain:** Run checks against upgraded local system R (`>= 4.6`, CRAN binaries — not Docker).

---

## 2. Core Architectural Decisions & Rationale

These decisions were finalized during brainstorming and formal design review and should not be revisited without explicit author approval:

* **Platform floors (`R >= 4.1.0`, `ggplot2 >= 3.5.0`):**
  * R 3.6–4.0 and `ggplot2 < 3.5.0` support is dropped so base R's native pipe `|>` can be used and untested `scale_name` version-branching shims are avoided.
  * `Imports` stays at `ggplot2 (>= 3.5.0)` rather than `>= 4.0.0`, with **zero runtime `ggplot2` version guards in `R/`**. Only the `ggplot2 >= 4.0.0` theme integration test uses `skip_if(utils::packageVersion("ggplot2") < "4.0.0")`.
* **Backward compatibility with `eightdegrees` `0.3.1` is NOT required for element names or `n == 0`:**
  * Palette element names must contain no punctuation other than underscores or dashes. Intentional renames for `0.4.0`: `Hurricaine` -> `Hurricane`, `Fort of na Fianna` -> `Fort of the Fianna`, `Devil's Ladder` -> `Devils Ladder`, `Missing Pink Value` -> `Dusty Rose`, `Missing Yellow Value` -> `Golden Grass` (`The Pilgrims Path` stays unchanged).
  * `core_range_pal(0)` and `munro_pal(0)` return `character(0)` rather than throwing an error (matching `scales`/`ggplot2` conventions).
  * Document all breaking changes in `NEWS.md`.
* **Preserve the 8-colour paired `Munro` palette:**
  * Eight Degrees Brewing concluded the Irish Munro Series at 6 beers in 2020. Keep all 8 colours to preserve paired-palette utility, naming `#DF93A8` (`Dusty Rose`) and `#E3A428` (`Golden Grass`) transparently in `@details` as unbrewed companion tints.
* **Public API & `ggplot2` 4.0 ergonomics:**
  * Export bare palette functions `core_range_pal(n = length(CoreRange), direction = 1)` and `munro_pal(n = length(Munro), direction = 1)` — **no** double-call closure factories (`pal_*()(n)`) and **no** custom theme-setting wrapper helpers. `ggplot2 >= 4.0.0` users pass bare `munro_pal` / `core_range_pal` directly to `ggplot2::theme(palette.colour.discrete = munro_pal)`.
  * `CoreRange` and `Munro` remain named reference vectors; `*_pal()` always returns unnamed hex vectors (`unname()`). `munro_pal(2)` selects by positional indices `c(2L, 5L)` (`#6F92B2`, `#DC6F14`), never hardcoded string names.
  * Follow `ggplot2` scale conventions: `direction = 1` / `-1` (never `reversed = FALSE`) on both `*_pal()` and `scale_*()`, and `scale_*(name = ggplot2::waiver(), ..., direction = 1, aesthetics = "fill"|"colour")` forwarding `name = name` explicitly without `scale_name`.
  * When `n > length(pal)` and `direction == -1`, reverse only the valid in-bounds colours *before* appending trailing `NA_character_` padding.
  * Out of scope: continuous/interpolated scales (`scale_*_c()`) and full custom aesthetic themes (`theme_eightdegrees()`).
* **Minimal dependencies & documentation hygiene:**
  * `Imports: ggplot2 (>= 3.5.0)`, `Suggests: testthat (>= 3.0.0)` only.
  * No offline vignette (`vignettes/` removed); drop `dplyr`, `colorBlindness`, `knitr`, `rmarkdown`, `VignetteBuilder`, and `LazyData: true`.
  * Single homepage (`README.Rmd` -> `README.md`; delete `index.Rmd`/`index.md`), using base R, `|>`, `ggplot2`, and local dev-only `colorspace` (not a transitive `ggplot2` 4.0 dependency) with figures under `man/figures/`.
  * Keep `@rdname Palettes` (`man/Palettes.Rd`) in place to avoid macOS case-insensitive APFS rename collisions; mark `R/eightdegrees-package.R` with `@keywords internal` so `pkgdown`'s explicit `reference:` index builds without errors; avoid fragile per-beer `eightdegrees.ie` deep links in Rd files.

---

## 3. Branching, Release, Tagging & `gh-pages` Lifecycle

| Branch / Ref | Role | `DESCRIPTION` Version | `pkgdown` Target |
| --- | --- | --- | --- |
| `agy/upgrades` (and subagent branches) | Active feature integration (subagents branch off `agy/upgrades` and PR back into it) | `0.3.1.9000` (dev) | None (PR checks only) |
| `master` | Always-installable stable dev version (`devtools::install_github("jebbd/eightdegrees")`) | `X.Y.Z.9000` (`0.3.1.9000` pre-CRAN -> `0.4.0.9000` post-acceptance) | `/dev/` on `gh-pages` (`development: { mode: auto }`) |
| `release/X.Y.Z` (e.g. `release/0.4.0`) | Short-lived CRAN submission & review-feedback branch | `X.Y.Z` (`0.4.0`) | None (prevents premature `/` deploy) |
| Tag `vX.Y.Z` + GitHub Release | Official CRAN release marker (created **only after** CRAN acceptance) | `X.Y.Z` (`0.4.0`) | `/` root on `gh-pages` |
| `gh-pages` | Automated Bootstrap 5 `pkgdown` output (`clean: false` preserves `/` and `/dev/`) | Generated | Live GitHub Pages site |

### Exact Release & Cutover Timing

1. **Pre-CRAN development:** Merge completed feature work (from subagent PRs -> `agy/upgrades` -> `master`) while keeping `master` on a `.9000` dev version (`0.3.1.9000`) so `master` pushes never publish an unaccepted release to `gh-pages` root `/`.
2. **CRAN submission (`release/0.4.0`):** Cut `release/0.4.0`, set `Version: 0.4.0`, pass all checks (`R-CMD-check.yaml` across Linux `oldrel-1`/`release`/`devel` + `ggplot2` 3.5.x, macOS `release`, Windows `release`; `urlchecker::url_check()`; `pkgdown::check_pkgdown()`/`build_site()`; Win-builder and macOS-builder), and submit to CRAN.
3. **If CRAN requests changes:** Commit fixes directly on `release/0.4.0` and re-submit `0.4.0` without touching `master`, rewriting tags, or incrementing the version number.
4. **Post-CRAN acceptance (strict order — never before CRAN confirms acceptance):**
   1. Merge `release/0.4.0` into `master`.
   2. Push git tag `v0.4.0` and publish the GitHub Release (triggers `.github/workflows/pkgdown.yaml` to deploy `0.4.0` to `gh-pages` root `/`).
   3. Verify `https://jebbd.github.io/eightdegrees/` loads without broken assets or 404s.
   4. *(One-time `0.4.0` cutover)* Switch GitHub Pages source from `master /docs` to `gh-pages /(root)`, then delete tracked `docs/*` from `master`, add `docs/` to `.gitignore`, and add the CRAN status badge to `README.Rmd` (re-knitting `README.md`).
   5. Bump `DESCRIPTION` on `master` to `0.4.0.9000` (triggers `/dev/` docs deploy without overwriting `/`, and restores dev version installs via `devtools::install_github()`).

---

## 4. Standard Verification Commands

* `styler::style_pkg()` — format R source and test files to the tidyverse style guide
* `pkgload::load_all(quiet = TRUE); lintr::lint_package()` — verify 0 tidyverse style lints
* `roxygen2::roxygenise()` — regenerate `NAMESPACE` and `man/*.Rd`
* `devtools::test()` — run `testthat` edition 3 unit & `ggplot2::layer_data(p)` scale tests
* `devtools::build_readme()` — knit `README.Rmd` -> `README.md` and `man/figures/README-*.png`
* `urlchecker::url_check()` — verify all URLs return valid HTTP status codes
* `pkgdown::check_pkgdown()` / `pkgdown::build_site()` — verify `_pkgdown.yml` and reference index
* `Sys.setenv("_R_CHECK_CRAN_INCOMING_REMOTE_" = "false"); rcmdcheck::rcmdcheck(args = c("--no-manual", "--as-cran"), error_on = "note")` — local CRAN check (must return 0 errors, 0 warnings, 0 notes; remote Win-builder/macOS-builder allow at most the 1 expected `New submission` NOTE on `0.4.0`)
