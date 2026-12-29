test_that("mp_to_quarterly returns quarter-start dates", {
  q <- mp_to_quarterly(mp_shock("nakamura_steinsson"), method = "sum")
  expect_s3_class(q, "mp_shock")
  expect_true(all(as.integer(format(q$date, "%m")) %in% c(1L, 4L, 7L, 10L)))
})

test_that("quarterly sum equals sum of underlying monthly shocks", {
  m <- mp_shock("bauer_swanson",
                start = "2008-01-01", end = "2008-12-31")
  q <- mp_to_quarterly(m, method = "sum")
  expect_equal(nrow(q), 4L)
  expect_equal(sum(q$shock), sum(m$shock))
})

test_that("quarterly mean method gives sensible magnitudes", {
  m <- mp_shock("nakamura_steinsson",
                start = "2008-01-01", end = "2008-12-31")
  q_sum  <- mp_to_quarterly(m, method = "sum")
  q_mean <- mp_to_quarterly(m, method = "mean")
  expect_equal(q_mean$shock * 3, q_sum$shock, tolerance = 1e-8)
})

test_that("quarterly end method returns last monthly shock in each quarter", {
  wx <- mp_shock("wu_xia", start = "2010-01-01", end = "2010-06-30")
  q_end <- mp_to_quarterly(wx, method = "end")
  expect_equal(nrow(q_end), 2L)
  expect_equal(q_end$shock,
               wx$shock[wx$date %in% as.Date(c("2010-03-01", "2010-06-01"))])
  # Levels are averaged whatever the method
  expect_equal(q_end$shadow_rate,
               c(mean(wx$shadow_rate[1:3]), mean(wx$shadow_rate[4:6])))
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

test_that("a series with no rows is refused in plain words", {
  none <- mp_shock("bauer_swanson")[0, ]
  expect_error(mp_to_quarterly(none), "has no rows")
})
