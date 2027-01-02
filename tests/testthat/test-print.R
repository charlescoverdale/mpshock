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

test_that("a series joined to the end of another keeps its name in quarters", {
  cols <- c("date", "shock", "series")
  join <- function(from) {
    rbind(mp_shock("gss_target", end = from - 1)[cols], mp_shock("bauer_swanson", start = from)[cols])
  }
  q <- mp_to_quarterly(join(as.Date("2001-01-01"))[c(200:1, 201:300), ])
  expect_identical(q$series, ifelse(q$date < as.Date("2001-01-01"), "gss_target", "bauer_swanson"))
  # A quarter with months of both has both names
  q <- mp_to_quarterly(join(as.Date("2001-02-01")))
  expect_identical(q$series[q$date == as.Date("2001-01-01")], "gss_target + bauer_swanson")

  panel <- data.frame(date = as.Date(c("2000-12-01", "2001-01-01")), shock = 1:2)
  expect_no_warning(out <- mp_align(join(as.Date("2001-01-01")), panel))
  expect_true("gss_target_bauer_swanson_shock" %in% names(out))
})
