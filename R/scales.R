.eightdegrees_discrete_scale <- function(
  aesthetics,
  pal_fn,
  direction,
  name,
  ...
) {
  direction <- .validate_direction(direction)
  palette <- if (direction == 1L) {
    pal_fn
  } else {
    function(n) pal_fn(n, direction = -1L)
  }
  ggplot2::discrete_scale(
    aesthetics = aesthetics,
    palette = palette,
    name = name,
    ...
  )
}

#' Discrete Colour and Fill Scales for `ggplot2`
#'
#' Discrete `scale_fill_*()` and `scale_colour_*()` / `scale_color_*()`
#' functions using the [CoreRange] and [Munro] palettes.
#'
#' @param name The name of the scale, used as the legend title. Defaults to
#'   [ggplot2::waiver()].
#' @param ... Additional arguments passed on to [ggplot2::discrete_scale()].
#' @param direction Sets the order of colours in the scale. If `1` (the
#'   default), colours are ordered as defined in the palette. If `-1`, the
#'   selected in-bounds colours are reversed.
#' @param aesthetics Character string or vector of aesthetic names that the
#'   scale works with. Defaults to `"fill"` for `scale_fill_*()` and
#'   `"colour"` for `scale_colour_*()` / `scale_color_*()`.
#'
#' @return A discrete `ggplot2` scale object.
#'
#' @examples
#' library(ggplot2)
#'
#' ggplot(iris, aes(x = Species, y = Sepal.Width, fill = Species)) +
#'   geom_violin() +
#'   scale_fill_core_range()
#'
#' ggplot(iris, aes(x = Sepal.Width, y = Sepal.Length, colour = Species)) +
#'   geom_point() +
#'   scale_colour_munro(direction = -1)
#'
#' if (utils::packageVersion("ggplot2") >= "4.0.0") {
#'   ggplot(iris, aes(x = Sepal.Width, y = Sepal.Length, colour = Species)) +
#'     geom_point() +
#'     theme(palette.colour.discrete = munro_pal)
#' }
#'
#' @rdname scales
#' @export
scale_fill_core_range <- function(
  name = ggplot2::waiver(),
  ...,
  direction = 1,
  aesthetics = "fill"
) {
  .eightdegrees_discrete_scale(
    aesthetics = aesthetics,
    pal_fn = core_range_pal,
    direction = direction,
    name = name,
    ...
  )
}

#' @rdname scales
#' @export
scale_colour_core_range <- function(
  name = ggplot2::waiver(),
  ...,
  direction = 1,
  aesthetics = "colour"
) {
  .eightdegrees_discrete_scale(
    aesthetics = aesthetics,
    pal_fn = core_range_pal,
    direction = direction,
    name = name,
    ...
  )
}

#' @rdname scales
#' @export
scale_color_core_range <- scale_colour_core_range

#' @rdname scales
#' @export
scale_fill_munro <- function(
  name = ggplot2::waiver(),
  ...,
  direction = 1,
  aesthetics = "fill"
) {
  .eightdegrees_discrete_scale(
    aesthetics = aesthetics,
    pal_fn = munro_pal,
    direction = direction,
    name = name,
    ...
  )
}

#' @rdname scales
#' @export
scale_colour_munro <- function(
  name = ggplot2::waiver(),
  ...,
  direction = 1,
  aesthetics = "colour"
) {
  .eightdegrees_discrete_scale(
    aesthetics = aesthetics,
    pal_fn = munro_pal,
    direction = direction,
    name = name,
    ...
  )
}

#' @rdname scales
#' @export
scale_color_munro <- scale_colour_munro
