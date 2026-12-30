.validate_n <- function(n) {
  if (
    !is.numeric(n) ||
      length(n) != 1L ||
      is.na(n) ||
      !is.finite(n) ||
      n < 0 ||
      n > .Machine$integer.max ||
      n != trunc(n)
  ) {
    stop("`n` must be a single finite non-negative integer.", call. = FALSE)
  }
  as.integer(n)
}

.validate_direction <- function(direction) {
  if (
    !is.numeric(direction) ||
      length(direction) != 1L ||
      is.na(direction) ||
      !(direction %in% c(1, -1))
  ) {
    stop(
      "`direction` must be a single numeric value: 1 or -1.",
      call. = FALSE
    )
  }
  as.integer(direction)
}

#' Palette Functions for Eight Degrees Brewing Palettes
#'
#' Return unnamed hexadecimal colour vectors from the [CoreRange] (6 colours)
#' or [Munro] (8 colours) palettes. Both functions are directly usable with
#' `ggplot2` (>= 4.0.0) theme palette elements such as
#' `ggplot2::theme(palette.colour.discrete = munro_pal)`.
#'
#' @param n A single finite non-negative integer specifying the number of
#'   colours to return. Defaults to the full palette length (`6` for
#'   `core_range_pal()`, `8` for `munro_pal()`). Passing `0` returns
#'   `character(0)`.
#' @param direction Sets the order of colours in the palette. If `1`
#'   (the default), colours are returned in standard order. If `-1`, the
#'   selected in-bounds colours are reversed before any trailing `NA` overflow
#'   padding is appended.
#'
#' @return An unnamed character vector of hexadecimal colour codes of length
#'   `n`. When `n` exceeds the palette size, a warning is emitted and excess
#'   entries are padded with trailing `NA_character_`.
#'
#' @details
#' For `munro_pal(2)`, a colour-vision-deficiency (CVD) safe blue-and-orange
#' pair (`#6F92B2`, `#DC6F14`; positions 2 and 5 of [Munro]) is selected
#' instead of the first two blue shades. When `direction = -1`, reversal is
#' applied after selecting those two colours (`#DC6F14`, `#6F92B2`).
#'
#' @examples
#' core_range_pal()
#' core_range_pal(3)
#' munro_pal(2)
#' munro_pal(4, direction = -1)
#'
#' @rdname palette_functions
#' @export
core_range_pal <- function(n = length(CoreRange), direction = 1) {
  n <- .validate_n(n)
  direction <- .validate_direction(direction)
  if (n == 0L) {
    return(character(0))
  }

  max_n <- length(CoreRange)
  cols <- unname(CoreRange[seq_len(min(n, max_n))])
  if (direction == -1L) {
    cols <- rev(cols)
  }
  if (n > max_n) {
    warning(
      "Insufficient values in CoreRange palette: ",
      n,
      " needed, only ",
      max_n,
      " available.",
      call. = FALSE
    )
    cols <- c(cols, rep(NA_character_, n - max_n))
  }
  cols
}

#' @rdname palette_functions
#' @export
munro_pal <- function(n = length(Munro), direction = 1) {
  n <- .validate_n(n)
  direction <- .validate_direction(direction)
  if (n == 0L) {
    return(character(0))
  }

  max_n <- length(Munro)
  if (n == 2L) {
    cols <- unname(Munro[c(2L, 5L)])
  } else {
    cols <- unname(Munro[seq_len(min(n, max_n))])
  }
  if (direction == -1L) {
    cols <- rev(cols)
  }
  if (n > max_n) {
    warning(
      "Insufficient values in Munro palette: ",
      n,
      " needed, only ",
      max_n,
      " available.",
      call. = FALSE
    )
    cols <- c(cols, rep(NA_character_, n - max_n))
  }
  cols
}
