#' Eight Degrees Brewing Colour Palettes
#'
#' Discrete colour palettes inspired by the core range and the limited-edition
#' Irish Munro series from Eight Degrees Brewing.
#'
#' @format Named character vectors of hexadecimal colour codes:
#' * `CoreRange`: 6 colours inspired by the Eight Degrees Brewing core range.
#' * `Munro`: 8 paired colours inspired by the Eight Degrees Brewing Irish
#'   Munro series.
#'
#' @return A named character vector of hexadecimal colour codes.
#'
#' @details
#' Eight Degrees Brewing concluded the Irish Munro series at six beers in 2020
#' (*Hill of the Serpent*, *Glen of Imaal*, *The Pilgrims Path*, *Fort of the
#' Fianna*, *Devils Ladder*, and *The Black Road*). To preserve the 8-colour
#' paired palette structure, `Munro` retains two unbrewed companion tints named
#' `Dusty Rose` (`#DF93A8`) and `Golden Grass` (`#E3A428`).
#'
#' `CoreRange` and `Munro` carry human-readable element names for reference.
#' When supplying palettes to `ggplot2` (>= 4.0.0) theme elements such as
#' `ggplot2::theme(palette.colour.discrete = ...)`, pass [core_range_pal()] or
#' [munro_pal()] instead of the named vectors so `ggplot2` assigns colours
#' positionally rather than matching beer names against data levels.
#'
#' @rdname Palettes
#' @export
CoreRange <- c( # nolint: object_name_linter.
  `Howling Gale` = "#4097C1",
  `Amber Ella` = "#CE5E3C",
  `Knockmealdown` = "#538A4B",
  `Sunburnt Red` = "#BD3440",
  `Hurricane` = "#96B9B3",
  `Barefoot Bohemian` = "#DF9D42"
)

#' @rdname Palettes
#' @export
Munro <- c( # nolint: object_name_linter.
  `Hill of the Serpent` = "#015576",
  `Glen of Imaal` = "#6F92B2",
  `The Pilgrims Path` = "#9E3776",
  `Dusty Rose` = "#DF93A8",
  `Fort of the Fianna` = "#DC6F14",
  `Golden Grass` = "#E3A428",
  `Devils Ladder` = "#C61435",
  `The Black Road` = "#333534"
)
