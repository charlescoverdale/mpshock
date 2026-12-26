# Each test pins a fault found in the December 2026 audit.

month <- function(x) format(x$date, "%Y-%m")
value <- function(x, months, col = "shock") x[[col]][match(months, month(x))]
help_text <- function(topic) {
  rd <- tools::Rd_db("mpshock")[[paste0(topic, ".Rd")]]
  text <- utils::capture.output(
    tools::Rd2txt(rd, options = list(underline_titles = FALSE))
  )
  gsub("[[:space:]]+", " ", paste(text, collapse = " "))
}

# 1. nakamura_steinsson ------------------------------------------------------

# Sheet "PolicyNewsShocks", column policy_news_shock, of the authors' file
# https://eml.berkeley.edu/~jsteinsson/papers/PolicyNewsShocksWeb.xlsx
ns_published <- c(
  "2000-02" = 0.0008308, "2000-03" = 0.0056992, "2000-05" = 0.0430389,
  "2000-06" = -0.0126322, "2000-08" = 0.014964, "2000-10" = 0.0286143,
  "2000-11" = 0.0078881, "2000-12" = 0.0281693, "2001-01" = 0.001645,
  "2001-03" = -0.0701219, "2001-05" = -0.0952495, "2001-06" = 0.062581,
  "2001-08" = -0.016669, "2001-10" = -0.0393187, "2001-11" = -0.1074802,
  "2001-12" = -0.0401457, "2002-01" = 0.0256809, "2002-03" = -0.0423784,
  "2002-05" = -0.0171498, "2002-06" = 0.0141912, "2002-08" = -0.0537513,
  "2002-09" = 0.0026578, "2002-11" = -0.0811143, "2002-12" = 0.0197528,
  "2003-01" = 0.0333455, "2003-03" = 0.0032819, "2003-05" = -0.0400162,
  "2003-06" = 0.1020654, "2003-08" = -0.014672, "2003-09" = 0.0036688,
  "2003-10" = -0.0468256, "2003-12" = 0.0263084, "2004-01" = 0.0848413,
  "2004-03" = -0.0295025, "2004-05" = 0.0096208, "2004-06" = -0.0051865,
  "2004-08" = 0.0313785, "2004-09" = -0.0002209, "2004-11" = -0.0086397,
  "2004-12" = -0.0003095, "2005-02" = -0.0062669, "2005-03" = 0.047054,
  "2005-05" = 0.0191051, "2005-06" = 0.030663, "2005-08" = -0.0065622,
  "2005-09" = 0.0252495, "2005-11" = 0.0120681, "2005-12" = -0.0084734,
  "2006-01" = 0.0257879, "2006-03" = 0.038131, "2006-05" = 0.0398945,
  "2006-06" = -0.019034, "2006-08" = -0.0176003, "2006-09" = 0.0153244,
  "2006-10" = -0.0002077, "2006-12" = -0.0135643, "2007-01" = -0.0002237,
  "2007-03" = -0.0426143, "2007-05" = 0.0287067, "2007-06" = 0.0132683,
  "2007-08" = -0.0072766, "2007-09" = -0.1323207, "2007-10" = 0.0490814,
  "2007-12" = 0.0327106, "2008-01" = -0.0731878, "2008-03" = 0.0381265,
  "2008-04" = -0.0500443, "2008-06" = -0.0219068, "2009-08" = -0.0040691,
  "2009-09" = -0.0518597, "2009-11" = -0.0049911, "2009-12" = 0.006277,
  "2010-01" = 0.0212716, "2010-03" = -0.0183998, "2010-04" = 0.0004841,
  "2010-06" = 0.009309, "2010-08" = -0.0092416, "2010-09" = 0.0009402,
  "2010-11" = 0.0060023, "2010-12" = 0.0052774, "2011-01" = 0.0020455,
  "2011-03" = 0.0064044, "2011-04" = -0.0040784, "2011-06" = 0.0087453,
  "2011-08" = -0.0098005, "2011-09" = 0.0388016, "2011-11" = 0.0119451,
  "2011-12" = 0.0113382, "2012-01" = -0.0051741, "2012-03" = 0.0133992,
  "2012-04" = 0.0042707, "2012-06" = 0.0173637, "2012-08" = 0.0169816,
  "2012-09" = 0.0159758, "2012-10" = 0.0038049, "2012-12" = 0.0059756,
  "2013-01" = 0.001356, "2013-03" = -0.0000599, "2013-05" = 0.0046244,
  "2013-06" = 0.0187323, "2013-07" = 0.0036962, "2013-09" = -0.0061215,
  "2013-10" = 0.0036962, "2013-12" = 0.0071432, "2014-01" = 0.0077151,
  "2014-03" = 0.0154908
)

test_that("nakamura_steinsson equals the published series at every meeting", {
  ns <- mp_shock("nakamura_steinsson")
  expect_length(ns_published, 106L)
  expect_lt(max(abs(value(ns, names(ns_published)) - ns_published)), 1e-6)
  other <- ns$shock[!month(ns) %in% names(ns_published)]
  expect_true(all(is.na(other) | other == 0))
})

# 2. hambur_haque_au ---------------------------------------------------------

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

# 3 and 9. beckers_au --------------------------------------------------------

test_that("beckers_au is dated by the first day of the quarter", {
  b <- mp_shock("beckers_au")
  quarters <- seq(as.Date("1994-01-01"), as.Date("2018-10-01"), by = "quarter")
  expect_identical(b$date, quarters)
  a <- mp_align(b, data.frame(date = quarters))
  expect_false(anyNA(a$shock))
  # The RBA cut by 0.75 at the November 2008 meeting
  expect_equal(value(b, "2008-10", "rate_chg"), -0.75)
})

test_that("the beckers_au help says rate_chg covers one meeting", {
  expect_match(help_text("beckers_au"), "not the change over the quarter")
})

# 4. gss_target and gss_path -------------------------------------------------

test_that("the GSS factors are labelled as standard deviations", {
  target <- mp_shock("gss_target")
  met <- target$shock[target$date < as.Date("2009-01-01")]
  # Swanson normalises over meetings; the monthly sums are close to that
  expect_equal(sd(met[!is.na(met) & met != 0]), 1, tolerance = 0.1)
  expect_identical(attr(target, "units"), "standard deviations")
  expect_identical(attr(mp_shock("gss_path"), "units"), "standard deviations")
})

# 5 and 12. mp_align() -------------------------------------------------------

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
  expect_identical(b$shock, 0)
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

# 6. Missing meetings --------------------------------------------------------

test_that("months whose meeting has no value at source are NA, others zero", {
  missing <- list(
    nakamura_steinsson = c("2001-04", "2001-09", "2008-08", "2008-09", "2008-10",
                           "2008-12", "2009-01", "2009-03", "2009-04", "2009-06",
                           "2010-05"),
    gss_target = c("2001-09", "2010-05"),
    gss_path = c("2001-09", "2010-05"),
    ukmpd = c("1998-07", "2001-03", "2003-04", "2020-05", "2020-08", "2020-11"),
    hambur_haque_au = c("2001-12", "2002-02", "2002-03", "2002-04", "2002-05",
                        "2002-06", "2002-07", "2002-08")
  )
  for (s in names(missing)) {
    x <- mp_shock(s)
    for (col in setdiff(names(x), c("date", "series"))) {
      expect_identical(month(x)[is.na(x[[col]])], missing[[s]], info = paste(s, col))
    }
  }
  # Months without a meeting: FOMC February 2009, MPC October 2020, RBA January
  expect_identical(value(mp_shock("nakamura_steinsson"), "2009-02"), 0)
  expect_identical(value(mp_shock("ukmpd"), "2020-10"), 0)
  expect_identical(value(mp_shock("hambur_haque_au"), "2002-01"), 0)
})

test_that("mp_to_quarterly and mp_cumulate do not turn a missing meeting into zero", {
  ns <- mp_shock("nakamura_steinsson")
  for (method in c("sum", "mean")) {
    q <- mp_to_quarterly(ns, method)
    expect_true(all(is.na(value(q, c("2008-07", "2008-10", "2009-01", "2009-04")))))
  }
  expect_equal(value(mp_to_quarterly(ns), "2008-04"),
               sum(ns_published[c("2008-04", "2008-06")]), tolerance = 1e-6)

  cum <- mp_cumulate(ns)
  expect_true(is.na(value(cum, "2008-09", "shock_cum")))
  up_to <- function(m) sum(ns_published[names(ns_published) <= m])
  expect_equal(value(cum, "2009-08", "shock_cum"), up_to("2009-08"), tolerance = 1e-5)

  roll <- mp_cumulate(ns, window = 3)
  expect_true(all(is.na(value(roll, c("2008-08", "2008-11", "2009-08"), "shock_roll"))))
  expect_equal(value(roll, "2009-09", "shock_roll"),
               sum(ns_published[c("2009-08", "2009-09")]), tolerance = 1e-6)
})

# 7. Levels in mp_to_quarterly() ---------------------------------------------

test_that("interest rate levels are averaged over the quarter", {
  wx <- mp_shock("wu_xia", start = "2019-10-01", end = "2019-12-31")
  for (method in c("sum", "mean", "end")) {
    q <- mp_to_quarterly(wx, method)
    # Federal funds rate at month end: 1.58, 1.56, 1.55
    expect_equal(q$effr, 1.563, tolerance = 1e-3)
    expect_equal(q$shadow_rate, sum(wx$shadow_rate) / 3)
  }
  expect_equal(mp_to_quarterly(wx)$shock, sum(wx$shock))
  # A cumulative sum is a level too
  cum <- mp_to_quarterly(mp_cumulate(wx))
  expect_equal(cum$shock_cum, mean(cumsum(wx$shock)))
})

test_that("mp_to_quarterly 'end' takes the last month whatever the row order", {
  bs <- mp_shock("bauer_swanson", start = "2008-01-01", end = "2008-03-31")
  expect_equal(mp_to_quarterly(bs[3:1, ], "end")$shock, 0.1397657, tolerance = 1e-6)
})

# 8. Dates -------------------------------------------------------------------

test_that("dates must put the year first", {
  expect_error(mp_shock("bauer_swanson", start = "01/02/2008"), "YYYY-MM-DD")
  expect_error(mp_shock("bauer_swanson", end = "31/12/2007"), "YYYY-MM-DD")
  expect_error(mp_shock("bauer_swanson", start = 2008), "YYYY-MM-DD")
  expect_error(mp_align(mp_shock("bauer_swanson"), data.frame(date = "01/02/2008")),
               "YYYY-MM-DD")
  expect_error(mp_shock("bauer_swanson", start = as.Date(NA)), "single date")
  # February 2008 to December 2023
  expect_identical(nrow(mp_shock("bauer_swanson", start = "2008-02-01")), 191L)
})

# 10. Help text --------------------------------------------------------------

test_that("the help pages agree with the sources", {
  expect_no_match(help_text("nakamura_steinsson"), "cuts .{0,60}are included in the series")
  expect_no_match(help_text("gss_path"), "variance rises")
  expect_match(help_text("cesa_bianchi_uk"), "30-minute window")
  expect_no_match(help_text("miranda_agrippino_ricco"), "Eurodollar futures")
  expect_match(help_text("jarocinski_karadi_mp"), "first principal component of five futures")
  expect_match(help_text("ukmpd"), "sums MPC announcements only")
  expect_match(help_text("hambur_haque_au"), "Yes and No!")
  expect_match(help_text("mpshock-package"), "Brennan, Jacobson, Matthes, and Walker")
  expect_no_match(help_text("mp_shock"), "matching the convention in Gertler")
})

# 11. Citation ---------------------------------------------------------------

test_that("citation metadata points at the right paper and version", {
  for (s in setdiff(mp_list()$series, "beckers_au")) {
    expect_identical(attr(mp_shock(s), "source_doi"),
                     mp_list()$doi[mp_list()$series == s], info = s)
  }
  expect_match(citation("mpshock")[1]$note, as.character(packageVersion("mpshock")),
               fixed = TRUE)
})
