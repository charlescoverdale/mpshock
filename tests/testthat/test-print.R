test_that("print.mp_shock returns x invisibly and emits a header", {
  s <- mp_shock("nakamura_steinsson")
  msgs <- testthat::capture_messages(
    out <- testthat::capture_output(val <- print(s))
  )
  expect_identical(val, s)
  expect_true(any(grepl("<mp_shock>", msgs)))
  expect_true(any(grepl("nakamura_steinsson", msgs)))
})

test_that("format.mp_shock returns a single-string summary", {
  s <- mp_shock("wu_xia")
  fs <- format(s)
  expect_type(fs, "character")
  expect_length(fs, 1L)
  expect_true(grepl("wu_xia", fs))
})

test_that("a stack of two series does not carry the first one's name", {
  us <- mp_shock("bauer_swanson")
  au <- mp_shock("beckers_au")
  cols <- c("date", "shock", "series")
  both <- rbind(us[cols], au[cols])
  expect_s3_class(both, "mp_shock")
  heading <- function(x) paste(testthat::capture_messages(capture.output(print(x))), collapse = "")
  expect_match(heading(both), "2 series \\[[0-9]+ obs")
  expect_no_match(heading(both), "monthly|quarterly")
  # Without the column that names them
  unnamed <- rbind(us[c("date", "shock")], au[c("date", "shock")])
  expect_no_match(heading(unnamed), "bauer_swanson|mp_source")
  expect_identical(attributes(rbind(us, us))[.mp_provenance], attributes(us)[.mp_provenance])
  # One series taken out of a stack keeps its own name in a quarterly table
  two <- rbind(us[cols], mp_shock("nakamura_steinsson")[cols])
  ns <- mp_to_quarterly(two[two$series == "nakamura_steinsson", ])
  expect_identical(unique(ns$series), "nakamura_steinsson")
})
