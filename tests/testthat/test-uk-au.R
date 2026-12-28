# Tests for UK and Australian series added in v0.1.0.

test_that("UKMPD has target, path, and qe columns", {
  x <- mp_shock("ukmpd")
  expect_true(all(c("date", "shock", "path", "qe", "series") %in% names(x)))
  # Target, path, qe should not be identical series
  expect_false(isTRUE(all.equal(x$shock, x$path)))
  expect_false(isTRUE(all.equal(x$shock, x$qe)))
})

test_that("UKMPD starts in June 1997", {
  x <- mp_shock("ukmpd")
  expect_equal(as.character(min(x$date)), "1997-06-01")
})

test_that("UKMPD QE factor has nonzero variance during 2009-2016 QE era", {
  x <- mp_shock("ukmpd",
                start = "2009-03-01", end = "2016-12-31")
  expect_gt(sd(x$qe, na.rm = TRUE), 0)
})

test_that("Cesa-Bianchi UK covers the EER published window", {
  x <- mp_shock("cesa_bianchi_uk")
  expect_equal(as.character(min(x$date)), "1997-06-01")
  expect_equal(as.character(max(x$date)), "2015-01-01")
})

test_that("Cloyne-Hurtgen UK narrative series has fewer obs than CTV", {
  ctv <- mp_shock("cesa_bianchi_uk")
  ch  <- mp_shock("cloyne_hurtgen_uk")
  expect_lte(nrow(ch), nrow(ctv))
})

test_that("Hambur-Haque AU has action, path, and term_premium columns", {
  x <- mp_shock("hambur_haque_au")
  expect_true(all(c("date", "shock", "action", "path", "term_premium",
                    "series") %in% names(x)))
  # shock equals the action factor for pipeline compatibility
  expect_equal(x$shock, x$action)
})

test_that("Hambur-Haque AU spans April 2001 to December 2019", {
  x <- mp_shock("hambur_haque_au")
  expect_equal(as.character(min(x$date)), "2001-04-01")
  expect_equal(as.character(max(x$date)), "2019-12-01")
})

test_that("Beckers AU has bt and rate_chg columns", {
  x <- mp_shock("beckers_au")
  expect_true(all(c("date", "shock", "bt", "rate_chg", "series")
                  %in% names(x)))
})

test_that("Beckers AU is quarterly (dates spaced by 3 months)", {
  x <- mp_shock("beckers_au")
  gaps <- as.integer(diff(x$date))
  # Quarterly spacing: roughly 90 days; allow 85-95 tolerance
  expect_true(median(gaps) > 85L && median(gaps) < 95L)
})

test_that("UK series all start in 1997 or later", {
  for (s in c("ukmpd", "cesa_bianchi_uk", "cloyne_hurtgen_uk")) {
    x <- mp_shock(s)
    expect_true(min(x$date) >= as.Date("1997-01-01"))
  }
})

test_that("AU series cover pre-GFC and GFC periods", {
  for (s in c("hambur_haque_au", "beckers_au")) {
    x <- mp_shock(s)
    expect_true(min(x$date) < as.Date("2008-01-01"))
    expect_true(max(x$date) > as.Date("2009-12-31"))
  }
})

test_that("hambur_haque_au matches Figure 5 of RDP 2023-04 in percentage points", {
  hh <- mp_shock("hambur_haque_au")
  # Quarterly contributions published in rdp-2023-04-graph-data.xlsx: action to
  # the 1-month OIS rate, path to the 2-year yield, premia to the 10-year yield
  fig5 <- data.frame(
    quarter = c("2001 Q2", "2001 Q3", "2008 Q4", "2009 Q1", "2019 Q2", "2019 Q4"),
    action = c(-0.039864527, -0.046702953, -0.797517937, 0.416810025,
               0.151135980, -0.060776978),
    path = c(0.02918311, 0.02103154, NA, NA, -0.03367083, 0.05304983),
    term_premium = c(-0.06379647, 0.04282233, NA, NA, -0.011976169, 0.004642551)
  )
  quarter <- paste0(format(hh$date, "%Y"), " ", quarters(hh$date))
  for (col in c("action", "path", "term_premium")) {
    total <- vapply(fig5$quarter, function(q) sum(hh[[col]][quarter == q]), 0)
    known <- !is.na(fig5[[col]])
    expect_equal(unname(total[known]), fig5[[col]][known], tolerance = 1e-6)
  }
  expect_identical(hh$shock, hh$action)
})

test_that("a positive hambur_haque_au shock is a tightening", {
  # Raw 3-month OIS surprise, m_3_surprise_raw in the RDP's supplementary files
  raw <- c("2001-04" = -0.15, "2008-10" = -0.58, "2008-11" = -0.34, "2009-03" = 0.27)
  hh <- mp_shock("hambur_haque_au")
  expect_lt(max(abs(value(hh, names(raw)) - raw)), 0.06)
})

test_that("beckers_au is dated by the first day of the quarter", {
  b <- mp_shock("beckers_au")
  quarters <- seq(as.Date("1994-01-01"), as.Date("2018-10-01"), by = "quarter")
  expect_identical(b$date, quarters)
  a <- mp_align(b, data.frame(date = quarters))
  expect_false(anyNA(a$shock))
  # The RBA cut by 0.75 at the November 2008 meeting
  expect_equal(value(b, "2008-10", "rate_chg"), -0.75)
})
