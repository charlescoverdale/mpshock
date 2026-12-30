test_that("mp_align left-joins shock onto target", {
  shock <- mp_shock("nakamura_steinsson")
  target <- data.frame(
    date = seq(as.Date("2008-01-01"), as.Date("2008-12-01"), by = "month"),
    gdp_growth = seq_len(12L) / 10
  )
  out <- mp_align(shock, target)
  expect_equal(nrow(out), nrow(target))
  expect_true("shock" %in% names(out))
  expect_true("gdp_growth" %in% names(out))
})

test_that("mp_align fill_zero fills gaps inside the series, not after it", {
  # A quarterly series on a monthly panel leaves two months in three empty
  shock <- mp_shock("beckers_au")
  target <- data.frame(
    date = seq(as.Date("2018-07-01"), as.Date("2019-06-01"), by = "month"),
    x = 1:12
  )
  expect_warning(out <- mp_align(shock, target, fill_zero = TRUE), "decision may have come later")
  expect_identical(out$shock[c(2, 3, 5, 6)], rep(0, 4))
  expect_true(all(out$shock[c(1, 4)] != 0))
  expect_true(all(is.na(out$shock[7:12])))
})

test_that("mp_align errors on bad inputs", {
  shock <- mp_shock("nakamura_steinsson")
  expect_error(mp_align("not a shock", data.frame(date = Sys.Date())),
               "mp_shock")
  expect_error(mp_align(shock, "not a frame"), "must be a data frame")
  expect_error(mp_align(shock, data.frame(x = 1)), "not found")
})

test_that("mp_align matches on the month, not the day", {
  bs <- mp_shock("bauer_swanson")
  published <- c(-0.1427686, 0.1397657)
  month_end <- data.frame(date = as.Date(c("2008-01-31", "2008-03-31")))
  for (fill in c(FALSE, TRUE)) {
    a <- mp_align(bs, month_end, fill_zero = fill)
    expect_equal(a$shock, published, tolerance = 1e-6)
    expect_identical(a$date, month_end$date)
  }
  # Midnight on 1 January in Tokyo is 31 December in UTC
  local <- data.frame(date = as.POSIXct("2008-01-01", tz = "Asia/Tokyo"))
  expect_equal(mp_align(bs, local)$shock, published[1], tolerance = 1e-6)
})

test_that("mp_align fills zeros only inside the span of the series", {
  bs <- mp_shock("bauer_swanson")
  bs <- bs[bs$shock != 0, ]
  # No FOMC meeting in February 2008; the series runs from 1988 to 2023
  panel <- data.frame(date = as.Date(c("1980-01-01", "2008-02-01", "2008-03-01",
                                       "2024-09-01")))
  expect_equal(mp_align(bs, panel, fill_zero = TRUE)$shock,
               c(NA, 0, 0.1397657, NA), tolerance = 1e-6)
})

test_that("mp_align does not fill levels, missing meetings or the user's columns", {
  wx <- mp_shock("wu_xia")
  wx <- wx[month(wx) != "2008-05", ]
  a <- suppressWarnings(
    mp_align(wx, data.frame(date = as.Date("2008-05-01")), fill_zero = TRUE)
  )
  expect_identical(a$shadow_rate, NA_real_)
  expect_identical(a$effr, NA_real_)
  expect_identical(a$shock, 0)

  b <- suppressWarnings(
    mp_align(mp_shock("beckers_au"), data.frame(date = as.Date("2008-11-01")),
             fill_zero = TRUE)
  )
  expect_identical(b$shock, NA_real_)
  expect_identical(b$rate_chg, NA_real_)

  ns <- mp_align(mp_shock("nakamura_steinsson"),
                 data.frame(date = as.Date("2008-09-01")), fill_zero = TRUE)
  expect_identical(ns$shock, NA_real_)

  own <- data.frame(date = as.Date(c("2008-01-01", "2008-03-01")), shock = c(NA, 5))
  expect_identical(mp_align(mp_shock("bauer_swanson"), own, fill_zero = TRUE)$shock,
                   c(NA, 5))
})

test_that("mp_align warns when nothing matches", {
  bs <- mp_shock("bauer_swanson")
  expect_warning(mp_align(bs, data.frame(date = as.Date("2030-01-01"))), "matches a month")
  expect_no_warning(mp_align(bs, data.frame(date = as.Date("2008-01-31"))))
})

test_that("a quarterly series is not moved or hidden in silence", {
  au <- mp_shock("beckers_au", start = "2000-01-01")
  # Dated at the end of the quarter, no row matches. Zeros would hide the values
  ends <- data.frame(date = as.Date(c("2008-03-31", "2008-06-30", "2008-12-31")))
  expect_warning(a <- mp_align(au, ends, fill_zero = TRUE), "matches a month")
  expect_identical(a$shock, rep(NA_real_, 3))

  # The RBA cut by 0.75 points on 4 November 2008. The help dates the shock there
  value <- au$shock[au$date == as.Date("2008-10-01")]
  au$date <- seq(as.Date("2000-02-01"), by = "3 months", length.out = nrow(au))
  months <- data.frame(date = seq(as.Date("2008-09-01"), as.Date("2008-12-01"), by = "month"))
  expect_no_warning(b <- mp_align(au, months, fill_zero = TRUE))
  expect_identical(b$shock, c(0, 0, value, 0))
  expect_equal(b$rate_chg[3], -0.75)
  # The series ends with the last quarter of 2018, whatever month its value is in
  ends <- data.frame(date = seq(as.Date("2018-11-01"), as.Date("2019-02-01"), by = "month"))
  expect_identical(is.na(mp_align(au, ends, fill_zero = TRUE)$shock), c(FALSE, FALSE, TRUE, TRUE))
  # Meetings in the second or the third month: still one value a quarter
  au$date[1:4] <- as.Date(c("2000-03-01", "2000-06-01", "2000-08-01", "2000-12-01"))
  expect_identical(is.na(mp_align(au, ends, fill_zero = TRUE)$shock), c(FALSE, FALSE, TRUE, TRUE))
  # Two months of a monthly series do not make it one that runs in steps of four
  two <- mp_shock("bauer_swanson", start = "2008-01-01", end = "2008-06-30")
  two <- two[format(two$date, "%m") %in% c("02", "06"), ]
  later <- data.frame(date = as.Date(c("2008-02-01", "2008-06-01", "2008-07-01", "2008-09-01")))
  expect_identical(is.na(mp_align(two, later, fill_zero = TRUE)$shock), c(FALSE, FALSE, TRUE, TRUE))
  # A panel by quarter, dated as the series is, needs no warning
  quarters <- data.frame(date = as.Date(c("2008-07-01", "2008-10-01")))
  expect_no_warning(mp_align(mp_shock("beckers_au"), quarters))
})

test_that("mp_align keeps the row order and does not clash on names", {
  panel <- data.frame(id = c("A", "A", "B", "B"),
                      date = as.Date(c("2008-01-01", "2008-03-01"))[c(1, 2, 1, 2)],
                      gdp = 1:4)
  a <- mp_align(mp_shock("bauer_swanson"), panel)
  expect_identical(a[names(panel)], panel)
  expect_identical(names(a), c("id", "date", "gdp", "shock", "mps_raw"))
  expect_equal(a$shock, c(-0.1427686, 0.1397657)[c(1, 2, 1, 2)], tolerance = 1e-6)

  b <- mp_align(mp_shock("gss_target"), a)
  expect_identical(names(b), c(names(a), "gss_target_shock"))
  expect_identical(b$shock, a$shock)
  # Swanson's file: 30 January and 22 January 2008 sum to -4.0239
  expect_equal(b$gss_target_shock[1], -4.0239, tolerance = 1e-6)
})

test_that("mp_align stops on stacked or empty series", {
  bs <- mp_shock("bauer_swanson")
  panel <- data.frame(date = as.Date("2008-01-01"))
  expect_error(mp_align(rbind(bs, bs), panel), "one row per month")
  expect_error(mp_align(bs[0, ], panel), "no rows")
})

test_that("mp_align says when a quarterly or yearly panel leaves months out", {
  bs <- mp_shock("bauer_swanson")
  on <- function(from, by, n) data.frame(date = seq(as.Date(from), by = by, length.out = n))
  expect_warning(q <- mp_align(bs, on("2008-01-01", "quarter", 4)), "3 months apart")
  # The value is still that of the row's own month
  expect_equal(q$shock, value(bs, c("2008-01", "2008-04", "2008-07", "2008-10")))
  expect_warning(mp_align(bs, on("2008-01-01", "quarter", 2)), "3 months apart")
  expect_warning(mp_align(bs, on("2005-12-31", "year", 4)), "12 months apart")
  expect_warning(mp_align(bs, on("2008-01-01", "6 months", 3)), "6 months apart")
  # An interest rate must not be added up, so the advice does not say so
  said <- capture_warnings(mp_align(mp_shock("wu_xia"), on("2009-01-01", "quarter", 4)))
  expect_match(said, "mp_to_quarterly")
  expect_no_match(said, "add")
  # End of quarter, a gap in the panel, two countries, rows out of order
  ends <- as.Date(c("2008-12-31", "2008-03-31", "2007-06-30", "2007-09-30"))
  expect_warning(mp_align(bs, data.frame(id = rep(1:2, each = 4), date = ends)),
                 "3 months apart")
  # Quarterly shocks on yearly rows lose three quarters in four
  expect_warning(mp_align(mp_to_quarterly(bs), on("2005-01-01", "year", 4)),
                 "every 3 months")
})

test_that("mp_align is silent when no month is left out", {
  bs <- mp_shock("bauer_swanson")
  on <- function(from, by, n) data.frame(date = seq(as.Date(from), by = by, length.out = n))
  expect_no_warning(mp_align(bs, on("2008-01-01", "month", 24)))
  expect_no_warning(mp_align(bs, on("2008-01-01", "day", 200)))
  expect_no_warning(mp_align(mp_to_quarterly(bs), on("2008-01-01", "quarter", 4)))
  expect_no_warning(mp_align(mp_shock("beckers_au"), on("2008-01-01", "quarter", 4)))
  # Months picked by hand, not a quarterly panel
  picked <- as.Date(c("2008-01-01", "2008-04-01", "2008-12-01", "2010-01-01"))
  expect_no_warning(mp_align(bs, data.frame(date = picked)))
  # One row, and a panel with no match at all, which has its own warning
  expect_no_warning(mp_align(bs, data.frame(date = as.Date("2008-01-31"))))
  expect_warning(mp_align(bs, on("2030-01-01", "quarter", 4)), "No row")
})
