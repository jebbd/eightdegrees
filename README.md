
# eightdegrees <img src="man/figures/logo.png" align="right" height="139" alt="" />

<!-- badges: start -->

[![R-CMD-check](https://github.com/jebbd/eightdegrees/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/jebbd/eightdegrees/actions/workflows/R-CMD-check.yaml)
[![License:
CC0-1.0](https://img.shields.io/badge/License-CC0%201.0-lightgrey.svg)](https://creativecommons.org/publicdomain/zero/1.0/)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
<!-- badges: end -->

`eightdegrees` provides discrete colour palettes, palette functions, and
`ggplot2` colour and fill scales inspired by the core range and
limited-edition Irish Munro series from Eight Degrees Brewing, an
independent Irish brewery in Mitchelstown, County Cork.

## Installation

You can install `eightdegrees` from CRAN once released, or install the
development version from GitHub:

``` r
# Install from CRAN (once available)
install.packages("eightdegrees")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("jebbd/eightdegrees")
```

## Palettes

`eightdegrees` exports two named palette vectors (`Munro` and
`CoreRange`), two bare palette functions (`munro_pal()` and
`core_range_pal()`), and corresponding `ggplot2` discrete scale
functions (`scale_colour_*()`, `scale_color_*()`, and `scale_fill_*()`).

``` r
library(eightdegrees)
library(ggplot2)

swatch_df <- function(pal, palette_name) {
  data.frame(
    palette = palette_name,
    x = seq_along(pal),
    name = names(pal),
    hex = unname(pal)
  )
}

swatches <- rbind(
  swatch_df(Munro, "Munro (8 colours)"),
  swatch_df(CoreRange, "CoreRange (6 colours)")
)
swatches$palette <- factor(
  swatches$palette,
  levels = c("Munro (8 colours)", "CoreRange (6 colours)")
)

swatches |>
  ggplot(aes(x = x, y = 1, fill = hex)) +
  geom_tile(width = 0.92, height = 0.72) +
  geom_text(
    aes(label = paste0(name, "\n", hex)),
    y = 0.48,
    size = 2.6,
    lineheight = 0.95
  ) +
  scale_fill_identity(guide = "none") +
  facet_wrap(~ palette, ncol = 1, scales = "free_x") +
  coord_cartesian(ylim = c(0.25, 1.45), clip = "off") +
  theme_void(base_size = 11) +
  theme(
    strip.text = element_text(face = "bold", hjust = 0, margin = margin(b = 4)),
    plot.margin = margin(6, 8, 6, 8)
  )
```

<img src="man/figures/README-swatches-1.png" alt="" width="100%" />

Eight Degrees Brewing concluded the Irish Munro series at six beers in
2020 (*Hill of the Serpent*, *Glen of Imaal*, *The Pilgrims Path*, *Fort
of the Fianna*, *Devils Ladder*, and *The Black Road*). To preserve the
8-colour paired palette structure, `Munro` retains two unbrewed
companion tints named `Dusty Rose` (`#DF93A8`) and `Golden Grass`
(`#E3A428`).

## Usage with `ggplot2`

Use `scale_colour_munro()` / `scale_fill_munro()` and
`scale_colour_core_range()` / `scale_fill_core_range()` (with
American-spelling aliases `scale_color_*()`) in `ggplot2` (&gt;= 3.5.0).
All scale functions support `direction = -1` to reverse palette order.

``` r
iris |>
  ggplot(aes(x = Sepal.Length, y = Sepal.Width, colour = Species)) +
  geom_point(size = 2.5, alpha = 0.9) +
  scale_colour_munro("Species") +
  theme_minimal()
```

<img src="man/figures/README-iris-point-1.png" alt="" width="100%" />

``` r
iris |>
  ggplot(aes(x = Species, y = Petal.Length, fill = Species)) +
  geom_violin(alpha = 0.9, trim = FALSE) +
  scale_fill_core_range(direction = -1, guide = "none") +
  theme_minimal()
```

<img src="man/figures/README-iris-violin-1.png" alt="" width="100%" />

### `ggplot2` &gt;= 4.0.0 theme palettes

With `ggplot2` 4.0.0 or later, you can pass the bare palette functions
`munro_pal` and `core_range_pal` directly to `theme()` (or
`update_theme()`) to set discrete palettes without adding individual
`scale_*()` layers:

``` r
iris |>
  ggplot(aes(x = Petal.Length, y = Petal.Width, colour = Species)) +
  geom_point(size = 2.5, alpha = 0.9) +
  theme_minimal() +
  theme(palette.colour.discrete = munro_pal)
```

<img src="man/figures/README-ggplot2-theme-1.png" alt="" width="100%" />

## Colour-vision deficiency

The full 8-colour `Munro` and 6-colour `CoreRange` palettes are **not**
colourblind-safe. However, requesting two colours from either palette
(`munro_pal(2)` or `core_range_pal(2)`) returns a colourblind-safe
blue-and-orange pair (`munro_pal(2)` specifically selects
`Glen of Imaal` and `Fort of the Fianna` rather than the first two blue
shades).

``` r
colorspace::swatchplot(
  "Munro (8)" = munro_pal(),
  "Munro (2)" = munro_pal(2),
  "CoreRange (6)" = core_range_pal(),
  "CoreRange (2)" = core_range_pal(2),
  cvd = TRUE
)
```

<img src="man/figures/README-cvd-comparison-1.png" alt="" width="100%" />

## Disclaimer

This package is an independent fan project inspired by the packaging
artwork of Eight Degrees Brewing. It is not affiliated with, endorsed
by, or sponsored by Eight Degrees Brewing.
