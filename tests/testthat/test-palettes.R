test_that("CoreRange and Munro palette vectors have expected structure and names", {
  expect_type(CoreRange, "character")
  expect_type(Munro, "character")
  expect_length(CoreRange, 6L)
  expect_length(Munro, 8L)

  expect_true(all(grepl("^#[0-9A-F]{6}$", CoreRange)))
  expect_true(all(grepl("^#[0-9A-F]{6}$", Munro)))

  expect_false(is.null(names(CoreRange)))
  expect_false(is.null(names(Munro)))
  expect_true(all(grepl("^[A-Za-z _-]+$", names(CoreRange))))
  expect_true(all(grepl("^[A-Za-z _-]+$", names(Munro))))

  expect_identical(
    names(CoreRange),
    c(
      "Howling Gale",
      "Amber Ella",
      "Knockmealdown",
      "Sunburnt Red",
      "Hurricane",
      "Barefoot Bohemian"
    )
  )
  expect_identical(
    names(Munro),
    c(
      "Hill of the Serpent",
      "Glen of Imaal",
      "The Pilgrims Path",
      "Dusty Rose",
      "Fort of the Fianna",
      "Golden Grass",
      "Devils Ladder",
      "The Black Road"
    )
  )
})

test_that("palette functions handle n == 0, defaults, and in-bounds counts", {
  expect_identical(core_range_pal(0), character(0))
  expect_identical(munro_pal(0), character(0))
  expect_identical(core_range_pal(0, direction = -1), character(0))
  expect_identical(munro_pal(0, direction = -1), character(0))

  expect_identical(core_range_pal(), unname(CoreRange))
  expect_identical(munro_pal(), unname(Munro))
  expect_null(names(core_range_pal()))
  expect_null(names(munro_pal()))

  for (n in seq_along(CoreRange)) {
    fwd <- core_range_pal(n)
    rev_cols <- core_range_pal(n, direction = -1)
    expect_null(names(fwd))
    expect_null(names(rev_cols))
    expect_identical(fwd, unname(CoreRange[seq_len(n)]))
    expect_identical(rev_cols, rev(unname(CoreRange[seq_len(n)])))
  }

  for (n in seq_along(Munro)) {
    fwd <- munro_pal(n)
    rev_cols <- munro_pal(n, direction = -1)
    expect_null(names(fwd))
    expect_null(names(rev_cols))
    expected <- if (n == 2L) c("#6F92B2", "#DC6F14") else unname(Munro[seq_len(n)])
    expect_identical(fwd, expected)
    expect_identical(rev_cols, rev(expected))
  }
})

test_that("munro_pal(2) selects CVD-safe blue/orange pair and reverses post-selection", {
  expect_identical(munro_pal(2), c("#6F92B2", "#DC6F14"))
  expect_identical(munro_pal(2, direction = -1), c("#DC6F14", "#6F92B2"))
  expect_null(names(munro_pal(2)))
  expect_null(names(munro_pal(2, direction = -1)))
})

test_that("palette functions warn on overflow and keep trailing NAs after reversal", {
  expect_warning(
    cr_over <- core_range_pal(8),
    "Insufficient values in CoreRange palette: 8 needed, only 6 available\\."
  )
  expect_identical(cr_over, c(unname(CoreRange), NA_character_, NA_character_))
  expect_null(names(cr_over))

  expect_warning(
    munro_over <- munro_pal(10),
    "Insufficient values in Munro palette: 10 needed, only 8 available\\."
  )
  expect_identical(munro_over, c(unname(Munro), NA_character_, NA_character_))
  expect_null(names(munro_over))

  expect_warning(
    cr_over_rev <- core_range_pal(8, direction = -1),
    "Insufficient values in CoreRange palette: 8 needed, only 6 available\\."
  )
  expect_identical(
    cr_over_rev,
    c(rev(unname(CoreRange)), NA_character_, NA_character_)
  )
  expect_null(names(cr_over_rev))

  expect_warning(
    munro_over_rev <- munro_pal(10, direction = -1),
    "Insufficient values in Munro palette: 10 needed, only 8 available\\."
  )
  expect_identical(
    munro_over_rev,
    c(rev(unname(Munro)), NA_character_, NA_character_)
  )
  expect_null(names(munro_over_rev))
})

test_that("palette functions reject invalid n inputs", {
  bad_n <- list(
    -1,
    NA,
    NA_real_,
    NaN,
    NULL,
    Inf,
    -Inf,
    1e12,
    2.5,
    c(1, 2),
    "a",
    TRUE,
    integer(0)
  )

  for (val in bad_n) {
    expect_error(core_range_pal(val), "`n`")
    expect_error(munro_pal(val), "`n`")
  }
})

test_that("palette functions reject invalid direction inputs", {
  bad_dir <- list(0, 2, NA, NA_real_, "1", TRUE)

  for (val in bad_dir) {
    expect_error(core_range_pal(3, direction = val), "`direction`")
    expect_error(munro_pal(3, direction = val), "`direction`")
  }
})
