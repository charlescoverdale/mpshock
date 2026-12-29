test_that("mp_list returns the expected schema", {
  m <- mp_list()
  expect_s3_class(m, "data.frame")
  expect_gte(nrow(m), 8L)
  expect_named(
    m,
    c("series", "author", "country", "frequency", "type",
      "start", "end", "n", "doi", "source_url", "description"),
    ignore.order = TRUE
  )
})

test_that("mp_list reports every bundled series", {
  m <- mp_list()
  required <- c(
    # US
    "nakamura_steinsson", "bauer_swanson",
    "gss_target", "gss_path",
    "jarocinski_karadi_mp", "jarocinski_karadi_cbi",
    "miranda_agrippino_ricco", "wu_xia",
    # UK
    "ukmpd", "cesa_bianchi_uk", "cloyne_hurtgen_uk",
    # AU
    "hambur_haque_au", "beckers_au"
  )
  for (s in required) {
    expect_true(s %in% m$series, info = paste("missing:", s))
  }
})

test_that("mp_list covers three countries", {
  m <- mp_list()
  expect_setequal(unique(m$country), c("US", "UK", "AU"))
})

test_that("mp_list returns 13 series", {
  m <- mp_list()
  expect_equal(nrow(m), 13L)
})

test_that("mp_list dates and counts are sensible", {
  m <- mp_list()
  expect_s3_class(m$start, "Date")
  expect_s3_class(m$end, "Date")
  expect_true(all(m$end >= m$start))
  expect_true(all(m$n > 0L))
  expect_match(m$doi, "^10\\.")
  # Crossref: Beckers, "Credit Spreads, Monetary Policy and the Price Puzzle"
  expect_identical(m$doi[m$series == "beckers_au"], "10.47688/rdp2020-01")
  expect_true(all(grepl("^https?://", m$source_url)))
})

test_that("mp_list type field classifies series correctly", {
  m <- mp_list()
  expect_true(all(m$type %in%
                    c("shock", "shadow_rate", "information",
                      "surprise", "narrative")))
  expect_equal(m$type[m$series == "wu_xia"], "shadow_rate")
  expect_equal(m$type[m$series == "jarocinski_karadi_cbi"], "information")
  expect_equal(m$type[m$series == "cloyne_hurtgen_uk"], "narrative")
  expect_equal(m$type[m$series == "beckers_au"], "narrative")
})

test_that("mp_list frequency covers monthly and quarterly", {
  m <- mp_list()
  expect_true("monthly" %in% m$frequency)
  expect_true("quarterly" %in% m$frequency)
  expect_equal(m$frequency[m$series == "beckers_au"], "quarterly")
})

test_that("mp_list spans the months that carry a shock", {
  m <- mp_list()
  for (i in seq_len(nrow(m))) {
    d <- mp_shock(m$series[i])
    dates <- d$date[!is.na(d$shock)]
    expect_equal(m$start[i], min(dates), info = m$series[i])
    expect_equal(m$end[i], max(dates), info = m$series[i])
    expect_equal(m$n[i], length(dates), info = m$series[i])
  }
  # wu_xia's effr column starts in 1960 but its shock starts in 1990
  expect_equal(m$start[m$series == "wu_xia"], as.Date("1990-02-01"))
})
