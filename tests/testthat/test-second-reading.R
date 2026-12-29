# Each test pins a fault found when the package was read a second time against
# the authors' files and papers (December 2026).

# Swanson's workbook, read with a separate XML reader rather than readxl: the 29
# announcements after October 2015, whose dates are stored as text
target_late <- c(
  "2015-12" = 0.3133, "2016-01" = 0.0061, "2016-03" = -0.1059,
  "2016-04" = 0.1044, "2016-06" = 0.0403, "2016-07" = 0.0919,
  "2016-09" = -0.3929, "2016-11" = 0.1187, "2016-12" = 0.0293,
  "2017-02" = 0.1318, "2017-03" = 0.2457, "2017-05" = 0.1931,
  "2017-06" = 0.3192, "2017-07" = 0.0966, "2017-09" = 0.0498,
  "2017-11" = 0.1391, "2017-12" = 0.1951, "2018-01" = 0.1757,
  "2018-03" = 0.1233, "2018-05" = 0.1627, "2018-06" = 0.0159,
  "2018-08" = 0.1917, "2018-09" = 0.3094, "2018-11" = 0.1275,
  "2018-12" = 0.4958, "2019-01" = 0.1321, "2019-03" = 0.3628,
  "2019-05" = -0.0233, "2019-06" = 0.4839
)
path_late <- c(
  "2015-12" = -0.0165, "2016-01" = -0.4571, "2016-03" = -1.8125,
  "2016-04" = 0.3297, "2016-06" = -0.7779, "2016-07" = 0.1571,
  "2016-09" = -0.1762, "2016-11" = 0.1751, "2016-12" = 1.3897,
  "2017-02" = -0.3792, "2017-03" = -1.3124, "2017-05" = 0.4046,
  "2017-06" = 0.3507, "2017-07" = -0.2104, "2017-09" = 1.1731,
  "2017-11" = 0.1403, "2017-12" = -0.2118, "2018-01" = 0.2490,
  "2018-03" = 0.1086, "2018-05" = -0.1906, "2018-06" = 0.8383,
  "2018-08" = -0.0519, "2018-09" = -0.1885, "2018-11" = 0.2713,
  "2018-12" = -0.0434, "2019-01" = -0.6669, "2019-03" = -1.2167,
  "2019-05" = -0.6911, "2019-06" = -2.0175
)

test_that("the Swanson factors run to June 2019, the end of his sample", {
  late <- list(gss_target = target_late, gss_path = path_late)
  for (s in names(late)) {
    x <- mp_shock(s, start = "2015-11-01")
    x$month <- format(x$date, "%Y-%m")
    expect_identical(x$month[x$shock != 0], names(late[[s]]))
    expect_equal(x$shock[x$shock != 0], unname(late[[s]]), tolerance = 1e-6)
    expect_equal(max(x$date), as.Date("2019-06-01"))
  }
})

provenance <- c("series", "frequency", "units", "source_doi", "source_url",
                "license", "downloaded")

test_that("a filtered series keeps its units and source", {
  for (s in mp_list()$series) {
    whole <- mp_shock(s)
    recent <- mp_shock(s, start = "2005-01-01", end = "2007-12-31")
    for (x in list(recent, whole[1:3, ], whole[whole$date > "2004-01-01", c("date", "shock")],
                   mp_cumulate(whole))) {
      expect_identical(attributes(x)[provenance], attributes(whole)[provenance], info = s)
    }
    expect_identical(attr(recent, "series"), s)
    expect_false(is.null(attr(recent, "units")))
  }
})

test_that("a quarterly series keeps everything but its frequency", {
  whole <- mp_shock("gss_target")
  q <- mp_to_quarterly(whole)
  same <- setdiff(provenance, "frequency")
  expect_identical(attributes(q)[same], attributes(whole)[same])
  expect_identical(attr(q, "units"), "standard deviations")
  expect_identical(attr(q[1:4, ], "frequency"), "quarterly")
  expect_message(print(utils::head(q)), "quarterly, 6 obs")
  # beckers_au is quarterly to begin with
  expect_message(print(mp_shock("beckers_au", end = "1995-12-31")), "quarterly, 8 obs")
})

test_that("one column of a series is a plain vector", {
  bs <- mp_shock("bauer_swanson")
  expect_null(attributes(bs[1:3, "shock"]))
  expect_type(bs[["shock"]], "double")
})

test_that("stacked series are not added together", {
  bs <- mp_shock("bauer_swanson")[c("date", "shock", "series")]
  both <- rbind(bs, mp_shock("gss_target")[names(bs)])
  expect_error(mp_to_quarterly(both), "one row per month")
  expect_error(mp_cumulate(both), "one row per month")
  expect_error(mp_align(both, data.frame(date = as.Date("2008-01-01"))),
               "one row per month")
  expect_message(utils::capture.output(print(both)), "2 series")
  expect_match(format(both), "bauer_swanson + gss_target", fixed = TRUE)
})

test_that("mp_cumulate follows the dates, not the order of the rows", {
  bs <- mp_shock("bauer_swanson", start = "2008-01-01", end = "2008-12-31")
  shuffled <- bs[c(7, 1, 12, 3, 2, 11, 5, 4, 10, 6, 9, 8), ]
  for (window in list(NULL, 3)) {
    a <- mp_cumulate(bs, window)
    b <- mp_cumulate(shuffled, window)
    expect_identical(b$date, shuffled$date)
    expect_equal(b[order(b$date), 5], a[[5]])
  }
  expect_equal(mp_cumulate(bs)$shock_cum, cumsum(bs$shock))
})

test_that("printing works without a date or series column", {
  bs <- mp_shock("bauer_swanson")
  expect_no_warning(expect_message(
    utils::capture.output(print(bs["shock"])), "bauer_swanson [monthly, 431 obs]",
    fixed = TRUE
  ))
  expect_message(print(bs[0, ]), "0 obs, empty")
})

test_that("a window with no observations says so", {
  expect_warning(x <- mp_shock("cloyne_hurtgen_uk", start = "2015-01-01"),
                 "1997-06-01 to 2009-02-01")
  expect_identical(nrow(x), 0L)
  expect_warning(mp_shock("wu_xia", start = "2010-01-01", end = "2009-01-01"),
                 "No observations")
})

test_that("mp_source gives the DOI, units and terms", {
  out <- NULL
  text <- capture_messages(out <- mp_source("beckers_au"))
  expect_match(text, "DOI: 10.47688/rdp2020-01", fixed = TRUE)
  expect_match(text, "percentage points")
  expect_match(text, "CC BY 4.0")
  expect_identical(out$units, "percentage points")
  text <- capture_messages(out <- mp_source("gss_path"))
  expect_match(text, "10.1016/j.jmoneco.2020.09.003", fixed = TRUE)
  expect_identical(out$units, "standard deviations")
})

test_that("no source is called public domain that is not", {
  # https://www.atlantafed.org/en/terms-of-use and
  # https://www.bankofengland.co.uk/legal
  expect_match(attr(mp_shock("wu_xia"), "license"), "Copyright Federal Reserve Bank of Atlanta")
  expect_match(attr(mp_shock("ukmpd"), "license"), "Copyright Bank of England")
  for (s in setdiff(mp_list()$series, "nakamura_steinsson")) {
    expect_no_match(attr(mp_shock(s), "license"), "public domain", ignore.case = TRUE)
  }
})

test_that("citations print the authors' surnames whole", {
  text <- paste(format(citation("mpshock")), collapse = " ")
  expect_match(text, "Bauer M, Swanson E", fixed = TRUE)
  expect_match(text, "Wu J, Xia F", fixed = TRUE)
})

test_that("the help describes the UK and Australian series as their authors do", {
  text <- function(topic) {
    rd <- help_db("mpshock")[[paste0(topic, ".Rd")]]
    out <- utils::capture.output(
      tools::Rd2txt(rd, options = list(underline_titles = FALSE))
    )
    gsub("[[:space:]]+", " ", paste(out, collapse = " "))
  }
  expect_match(text("cesa_bianchi_uk"), "monthly values are not sums")
  expect_match(text("cesa_bianchi_uk"), "Inflation Report")
  expect_match(text("cloyne_hurtgen_uk"), "current quarter and the two ahead")
  expect_no_match(text("cloyne_hurtgen_uk"), "two years")
  expect_no_match(text("ukmpd"), "FTSE")
  expect_match(text("ukmpd"), "gilt yields")
  expect_no_match(text("beckers_au"), "domestic credit spreads")
  expect_match(text("beckers_au"), "US BBB corporate bonds")
  expect_match(text("hambur_haque_au"), "term structure model")
  expect_match(text("gss_target"), "July 1991 to June 2019")
})
