centred <- c("nakamura_steinsson", "bauer_swanson", "gss_target", "gss_path",
             "miranda_agrippino_ricco", "hambur_haque_au", "beckers_au")

test_that("the help says which series add up to zero, and is right", {
  total <- vapply(mp_list()$series, function(s) sum(mp_shock(s)$shock, na.rm = TRUE), 0)
  expect_setequal(names(total)[abs(total) < 0.001], centred)
  # The rest are a long way from zero, so the line between them is clear
  expect_true(all(abs(total[setdiff(names(total), centred)]) > 0.1))

  text <- help_text("mp_cumulate")
  zero <- sub(".*zero by construction: (.*?)\\. Added up.*", "\\1", text, perl = TRUE)
  rest <- sub(".*The others, (.*?), do not\\..*", "\\1", text, perl = TRUE)
  words <- function(x) regmatches(x, gregexpr("[a-z]+(_[a-z]+)+|ukmpd", x))[[1]]
  expect_setequal(words(zero), centred)
  expect_setequal(words(rest), setdiff(names(total), centred))
})

test_that("a centred running total ends at zero, as the help example says", {
  for (s in c("jarocinski_karadi_mp", "nakamura_steinsson")) {
    x <- mp_shock(s, start = "2000-02-01", end = "2014-03-31")
    x$shock <- x$shock - mean(x$shock, na.rm = TRUE)
    expect_equal(mp_cumulate(x)$shock_cum[nrow(x)], 0, tolerance = 1e-10)
  }
})

test_that("every zero in cesa_bianchi_uk is a month with an announcement", {
  ctv <- mp_shock("cesa_bianchi_uk")
  zeros <- month(ctv)[ctv$shock == 0]
  expect_length(zeros, 14L)
  # The Bank's own database has a surprise for the MPC in each of them
  expect_true(all(abs(value(mp_shock("ukmpd"), zeros)) > 0))
  expect_match(help_text("mp_shock"), "except in cesa_bianchi_uk")
  text <- help_text("cesa_bianchi_uk")
  for (d in unique(format(as.Date(paste0(zeros, "-01")), "%Y"))) expect_match(text, d)
  expect_match(text, "every one of the 14 months")
})

test_that("the help lists the months that nakamura_steinsson covers in part", {
  # Second number: sheet "PolicyNewsShocks1995" of the authors' file, summed by
  # month, https://eml.berkeley.edu/~jsteinsson/papers/PolicyNewsShocksWeb.xlsx
  part <- data.frame(month = c("2001-01", "2007-08", "2008-01", "2008-03"),
                     all = c(-0.1338841, 0.0252151, -0.0844862, 0.0501258))
  ns <- mp_shock("nakamura_steinsson")
  text <- help_text("nakamura_steinsson")
  for (i in seq_len(nrow(part))) {
    row <- paste(format(as.Date(paste0(part$month[i], "-01")), "%B %Y"),
                 sprintf("%.3f", value(ns, part$month[i])), sprintf("%.3f", part$all[i]))
    expect_match(text, row, fixed = TRUE)
  }
})

test_that("the help says that the US series count different announcements in the crisis", {
  jk <- mp_shock("jarocinski_karadi_mp")
  crisis <- jk$date >= as.Date("2008-09-01") & jk$date <= as.Date("2009-06-01")
  expect_equal(round(value(jk, "2008-11"), 3), -0.146)
  expect_equal(round(sum(jk$shock[crisis]), 3), -0.352)
  for (s in c("bauer_swanson", "nakamura_steinsson", "gss_target")) {
    expect_identical(value(mp_shock(s), "2008-11"), 0)
  }
  expect_equal(round(value(mp_shock("miranda_agrippino_ricco"), "2008-11"), 3), 0.061)
  expect_match(help_text("jarocinski_karadi_mp"), "-0.146, out of -0.352", fixed = TRUE)
  expect_match(help_text("miranda_agrippino_ricco"), "holds 0.061", fixed = TRUE)
  expect_no_match(help_text("bauer_swanson"), "genuinely exogenous")
})
