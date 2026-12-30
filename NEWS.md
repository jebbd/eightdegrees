# eightdegrees 0.4.0

## Breaking changes

* Standardised palette element names to remove punctuation and fix typos/placeholders:
  * `CoreRange`: renamed `"Hurricaine"` to `"Hurricane"`.
  * `Munro`: renamed `"Missing Pink Value"` to `"Dusty Rose"`, `"Fort of na Fianna"` to `"Fort of the Fianna"`, `"Missing Yellow Value"` to `"Golden Grass"`, and `"Devil's Ladder"` to `"Devils Ladder"` (`"The Pilgrims Path"` is unchanged).
* `core_range_pal(0)` and `munro_pal(0)` now return `character(0)` instead of raising an error, matching `scales` and `ggplot2` conventions.
* Raised minimum required versions to `R (>= 4.1.0)` and `ggplot2 (>= 3.5.0)`.

## New features & improvements

* Exported bare palette functions `core_range_pal(n = length(CoreRange), direction = 1)` and `munro_pal(n = length(Munro), direction = 1)`. Both return unnamed hexadecimal colour vectors and can be passed directly to `ggplot2` (>= 4.0.0) theme elements such as `ggplot2::theme(palette.colour.discrete = munro_pal)`.
* Added `direction` (`1` or `-1`), `aesthetics`, and explicit `name = ggplot2::waiver()` arguments to all six discrete scale wrappers (`scale_fill_core_range()`, `scale_colour_core_range()`, `scale_color_core_range()`, `scale_fill_munro()`, `scale_colour_munro()`, and `scale_color_munro()`).
* Removed the deprecated/removed `scale_name` argument from `ggplot2::discrete_scale()` calls for full compatibility with `ggplot2` 3.5.x and 4.0.x.
* Decoupled `munro_pal(2)` colourblind-safe blue/orange selection from hardcoded element names (using positional indices `c(2L, 5L)`), added strict validation for `n` and `direction`, and ensured `direction = -1` reverses valid colours before appending trailing `NA_character_` overflow padding.

## Documentation & package hygiene

* Removed the offline vignette (`vignettes/`) and dropped `dplyr`, `colorBlindness`, `knitr`, `rmarkdown`, `VignetteBuilder`, and `LazyData: true` from `DESCRIPTION`.
* Rebuilt `README.Rmd` using base R, `|>`, and `ggplot2`, moved the package hex logo and knitted README figures to `man/figures/`, and removed duplicate `index.Rmd`/`index.md` files and static `inst/pngs/` assets.
