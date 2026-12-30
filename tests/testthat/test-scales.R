test_that("all six scale_*() functions render expected hex colours without warnings", {
  df3 <- data.frame(
    x = factor(c("A", "B", "C"), levels = c("A", "B", "C")),
    y = c(1, 2, 3)
  )

  p_fill_cr <- df3 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, fill = x)) +
    ggplot2::geom_col() +
    scale_fill_core_range()
  expect_no_warning(ld_fill_cr <- ggplot2::layer_data(p_fill_cr))
  expect_identical(ld_fill_cr$fill, core_range_pal(3))

  p_colour_cr <- df3 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, colour = x)) +
    ggplot2::geom_point() +
    scale_colour_core_range()
  expect_no_warning(ld_colour_cr <- ggplot2::layer_data(p_colour_cr))
  expect_identical(ld_colour_cr$colour, core_range_pal(3))

  p_color_cr <- df3 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, color = x)) +
    ggplot2::geom_point() +
    scale_color_core_range()
  expect_no_warning(ld_color_cr <- ggplot2::layer_data(p_color_cr))
  expect_identical(ld_color_cr$colour, core_range_pal(3))

  p_fill_munro <- df3 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, fill = x)) +
    ggplot2::geom_col() +
    scale_fill_munro()
  expect_no_warning(ld_fill_munro <- ggplot2::layer_data(p_fill_munro))
  expect_identical(ld_fill_munro$fill, munro_pal(3))

  p_colour_munro <- df3 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, colour = x)) +
    ggplot2::geom_point() +
    scale_colour_munro()
  expect_no_warning(ld_colour_munro <- ggplot2::layer_data(p_colour_munro))
  expect_identical(ld_colour_munro$colour, munro_pal(3))

  p_color_munro <- df3 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, color = x)) +
    ggplot2::geom_point() +
    scale_color_munro()
  expect_no_warning(ld_color_munro <- ggplot2::layer_data(p_color_munro))
  expect_identical(ld_color_munro$colour, munro_pal(3))
})

test_that("Munro scales at n = 2 and direction = 1 / -1 render expected colours", {
  df2 <- data.frame(
    x = factor(c("A", "B"), levels = c("A", "B")),
    y = c(1, 2)
  )

  p_munro2 <- df2 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, fill = x)) +
    ggplot2::geom_col() +
    scale_fill_munro(direction = 1)
  expect_no_warning(ld_munro2 <- ggplot2::layer_data(p_munro2))
  expect_identical(ld_munro2$fill, c("#6F92B2", "#DC6F14"))

  p_munro2_rev <- df2 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, colour = x)) +
    ggplot2::geom_point() +
    scale_colour_munro(direction = -1)
  expect_no_warning(ld_munro2_rev <- ggplot2::layer_data(p_munro2_rev))
  expect_identical(ld_munro2_rev$colour, c("#DC6F14", "#6F92B2"))

  df4 <- data.frame(
    x = factor(LETTERS[1:4], levels = LETTERS[1:4]),
    y = 1:4
  )

  p_cr_rev <- df4 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, fill = x)) +
    ggplot2::geom_col() +
    scale_fill_core_range(direction = -1)
  expect_no_warning(ld_cr_rev <- ggplot2::layer_data(p_cr_rev))
  expect_identical(ld_cr_rev$fill, core_range_pal(4, direction = -1))

  p_munro_rev <- df4 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, fill = x)) +
    ggplot2::geom_col() +
    scale_fill_munro(direction = -1)
  expect_no_warning(ld_munro_rev <- ggplot2::layer_data(p_munro_rev))
  expect_identical(ld_munro_rev$fill, munro_pal(4, direction = -1))
})

test_that("scales support positional name, ... forwarding, and aesthetics override", {
  df3 <- data.frame(
    x = factor(c("A", "B", "C"), levels = c("A", "B", "C")),
    y = c(1, 2, 3)
  )

  sc_named <- scale_fill_munro("Beer Style", guide = "none")
  expect_identical(sc_named$name, "Beer Style")
  expect_identical(sc_named$guide, "none")

  p_named <- df3 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, fill = x)) +
    ggplot2::geom_col() +
    sc_named
  expect_no_warning(ld_named <- ggplot2::layer_data(p_named))
  expect_identical(ld_named$fill, munro_pal(3))

  p_both <- df3 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, colour = x, fill = x)) +
    ggplot2::geom_point(shape = 21) +
    scale_colour_core_range(aesthetics = c("colour", "fill"))
  expect_no_warning(ld_both <- ggplot2::layer_data(p_both))
  expect_identical(ld_both$colour, core_range_pal(3))
  expect_identical(ld_both$fill, core_range_pal(3))
})

test_that("scales warn on overflow and validate direction eagerly", {
  df7 <- data.frame(
    x = factor(LETTERS[1:7], levels = LETTERS[1:7]),
    y = 1:7
  )
  p_cr_over <- df7 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, fill = x)) +
    ggplot2::geom_col() +
    scale_fill_core_range()
  expect_warning(
    ld_cr_over <- ggplot2::layer_data(p_cr_over),
    "CoreRange"
  )
  expect_identical(ld_cr_over$fill[1:6], unname(CoreRange))

  df9 <- data.frame(
    x = factor(LETTERS[1:9], levels = LETTERS[1:9]),
    y = 1:9
  )
  p_munro_over <- df9 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, colour = x)) +
    ggplot2::geom_point() +
    scale_colour_munro(direction = -1)
  expect_warning(
    ld_munro_over <- ggplot2::layer_data(p_munro_over),
    "Munro"
  )
  expect_identical(ld_munro_over$colour[1:8], rev(unname(Munro)))

  expect_error(scale_fill_core_range(direction = 0), "`direction`")
  expect_error(scale_colour_core_range(direction = 2), "`direction`")
  expect_error(scale_color_core_range(direction = NA), "`direction`")
  expect_error(scale_fill_munro(direction = "1"), "`direction`")
  expect_error(scale_colour_munro(direction = TRUE), "`direction`")
  expect_error(scale_color_munro(direction = 0), "`direction`")
})

test_that("bare palette functions work with ggplot2 >= 4.0.0 theme palettes", {
  skip_if(utils::packageVersion("ggplot2") < "4.0.0")

  df2 <- data.frame(
    x = factor(c("A", "B"), levels = c("A", "B")),
    y = c(1, 2)
  )
  df4 <- data.frame(
    x = factor(LETTERS[1:4], levels = LETTERS[1:4]),
    y = 1:4
  )

  p_theme_col2 <- df2 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, colour = x)) +
    ggplot2::geom_point() +
    ggplot2::theme(palette.colour.discrete = munro_pal)
  expect_no_warning(ld_col2 <- ggplot2::layer_data(p_theme_col2))
  expect_identical(ld_col2$colour, c("#6F92B2", "#DC6F14"))

  p_theme_both <- df4 |>
    ggplot2::ggplot(ggplot2::aes(x = x, y = y, colour = x, fill = x)) +
    ggplot2::geom_col() +
    ggplot2::theme(
      palette.colour.discrete = munro_pal,
      palette.fill.discrete = core_range_pal
    )
  expect_no_warning(ld_both <- ggplot2::layer_data(p_theme_both))
  expect_identical(ld_both$colour, munro_pal(4))
  expect_identical(ld_both$fill, core_range_pal(4))
})
