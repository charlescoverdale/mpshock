# Build data/wu_xia.rda
#
# Source: Wu, J. C., & Xia, F. D. (2016). Measuring the Macroeconomic Impact
# of Monetary Policy at the Zero Lower Bound. Journal of Money, Credit and
# Banking 48(2-3): 253-291. DOI: 10.1111/jmcb.12300
#
# Data maintained by the Federal Reserve Bank of Atlanta at
# https://www.atlantafed.org/research-and-data/data/wu-xia-shadow-federal-funds-rate
# The Bank holds the copyright. Its terms of use allow reproduction with
# attribution to the Federal Reserve Bank of Atlanta, not for commercial gain:
# https://www.atlantafed.org/en/terms-of-use
#
# The workbook is not in git: download it from the page above and save it as
# data-raw/WuXiaShadowRate.xlsx. The Bank suspended updates in April 2022, so
# the file has not changed since.
#
# The bundled series is the monthly Wu-Xia shadow federal funds rate, with
# the companion effective federal funds rate alongside. The shadow rate is
# the short rate implied by the authors' term structure model when the federal
# funds rate is at its lower bound (2008-12 to 2015-12 and from 2020-03). Unit is percentage points,
# annualised.
#
# Note: this is a stance measure (level), not a shock. Users running IRFs
# with shadow rates typically first-difference the series; see the package
# README for the standard recipe.

library(readxl)

raw_xlsx <- "data-raw/WuXiaShadowRate.xlsx"
stopifnot(file.exists(raw_xlsx))

d <- readxl::read_excel(raw_xlsx, sheet = "Data", col_names = TRUE)

# Reshape: drop empty cols, rename, coerce date
d <- d[, c(1, 2, 3)]
names(d) <- c("date", "effr", "shadow_rate")
d$date <- as.Date(d$date)
d$effr <- as.numeric(d$effr)
d$shadow_rate <- as.numeric(d$shadow_rate)

# Every row must have a date and a rate; a row that does not parse is a fault,
# not something to drop
stopifnot(!anyNA(d$date), !anyNA(d$effr),
          identical(d$date, seq(as.Date("1960-01-01"), as.Date("2022-02-01"),
                                by = "month")))

# First-difference of shadow rate as the "shock" default column: this makes
# the series directly comparable with other mp_shock objects and usable as
# an impulse variable in LPs and VARs. Users who want the level can use
# `shadow_rate`.
d <- d[order(d$date), , drop = FALSE]
d$shock <- c(NA_real_, diff(d$shadow_rate))
d$series <- "wu_xia"

out <- d[, c("date", "shock", "shadow_rate", "effr", "series"), drop = FALSE]
row.names(out) <- NULL

class(out) <- c("mp_shock", "data.frame")
attr(out, "series") <- "wu_xia"
attr(out, "frequency") <- "monthly"
attr(out, "units") <- "percentage points per annum"
attr(out, "source_doi") <- "10.1111/jmcb.12300"
attr(out, "source_url") <- "https://www.atlantafed.org/research-and-data/data/wu-xia-shadow-federal-funds-rate"
attr(out, "license") <- "Copyright Federal Reserve Bank of Atlanta; non-commercial reproduction with attribution"
attr(out, "downloaded") <- as.Date("2026-04-18") # date of the workbook
attr(out, "note") <- "shock = first difference of shadow_rate"

wu_xia <- out

# Sanity checks
stopifnot(nrow(wu_xia) > 500)
stopifnot(inherits(wu_xia$date, "Date"))
stopifnot(all(c("date", "shock", "shadow_rate", "effr", "series") %in% names(wu_xia)))

# Save
if (!dir.exists("data")) dir.create("data")
save(wu_xia, file = "data/wu_xia.rda", compress = "xz", version = 3)

message(sprintf(
  "wu_xia: %d obs, %s to %s, shadow_rate range [%.2f, %.2f]",
  nrow(wu_xia),
  format(min(wu_xia$date)),
  format(max(wu_xia$date)),
  min(wu_xia$shadow_rate, na.rm = TRUE),
  max(wu_xia$shadow_rate, na.rm = TRUE)
))
