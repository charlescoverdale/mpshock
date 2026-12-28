test_that("the beckers_au help says rate_chg covers one meeting", {
  expect_match(help_text("beckers_au"), "not the change over the quarter")
})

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
