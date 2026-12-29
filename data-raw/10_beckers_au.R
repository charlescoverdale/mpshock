# Build data/beckers_au.rda
#
# Source: Beckers, B. (2020). "Credit Spreads, Monetary Policy and the
# Price Puzzle." Reserve Bank of Australia Research
# Discussion Paper 2020-01. DOI: 10.47688/rdp2020-01
#
# Data: RBA supplementary ZIP, Results/rr_shocks.xlsx
# https://www.rba.gov.au/publications/rdp/2020/2020-01/
#   rdp-2020-01-supplementary-information.zip
# License: Creative Commons Attribution 4.0 International
# (https://www.rba.gov.au/copyright/).
#
# The Beckers series is a Romer-Romer-style identified monetary-policy
# shock for Australia: the residual of RBA cash-rate changes on the lagged cash
# rate and the Bank's forecasts and forecast revisions (Bishop-Tulip, "BT").
# "BT-CS1" to "BT-CS4" each add one financial measure (three credit spreads and
# the VIX). The headline series "BT-CS" adds the three credit spreads together.
# Quarterly frequency, 1994-Q1 to 2018-Q4.

library(readxl)

raw_xlsx <- "data-raw/beckers_extract/rr_shocks.xlsx"
stopifnot(file.exists(raw_xlsx))

d <- readxl::read_excel(raw_xlsx, sheet = "Sheet1", col_names = TRUE)
# The file dates each quarter by the month of one Board meeting (March, June,
# September, December to 1999; February, May, August, November after). Store
# the first day of the quarter so the series joins to quarterly data.
meeting <- as.Date(d$Date)
quarter_month <- 3L * ((as.integer(format(meeting, "%m")) - 1L) %/% 3L) + 1L
d$date <- as.Date(sprintf("%s-%02d-01", format(meeting, "%Y"), quarter_month))

# shock    = BT-CS (Beckers's credit-spread-augmented RR shock, preferred)
# bt       = Bishop-Tulip RR shock (pre-credit-spread version)
# rate_chg = cash rate change at that meeting, not over the whole quarter
d$shock    <- as.numeric(d$`BT-CS`)
d$bt       <- as.numeric(d$`Bishop-Tulip (BT)`)
d$rate_chg <- as.numeric(d$`Cash Rate Change`)
stopifnot(!anyNA(d[c("date", "shock", "bt", "rate_chg")]))

# Estimate both rules again from the RBA's monthly data and compare: the
# regressors are those of Code/02a_rr_regression.r in the zip
beckers_data <- new.env()
unzip("data-raw/beckers_au.zip", files = "Data/data_final.RData",
      exdir = tempdir())
load(file.path(tempdir(), "Data", "data_final.RData"), beckers_data)
monthly <- as.data.frame(beckers_data$data_mthly)
lag1 <- function(x) c(NA, x[-length(x)])
spreads <- c("sprd_ir_bab_ois3", "sprd_ir_lbiz_bab3", "sprd_ir_us_cbb_gb10")
monthly[c("lagged_cr", spreads)] <- lapply(monthly[c("cr", spreads)], lag1)
monthly <- monthly[which(monthly$fc_mth == 1 &
                           as.Date(monthly$Date) >= as.Date("1994-01-01") &
                           as.Date(monthly$Date) <= as.Date("2018-12-31")), ]
forecasts <- c("fccpiiq2", "fcgdpq2", "fcurq0", "fcrcpiiq2", "fcrgdpq2")
residual <- function(x) {
  unname(residuals(lm(reformulate(x, "cr_chg"), monthly,
                      na.action = na.exclude)))
}
stopifnot(
  max(abs(residual(c("lagged_cr", forecasts)) - d$bt)) < 1e-10,
  max(abs(residual(c("lagged_cr", forecasts, spreads)) - d$shock)) < 1e-10
)

out <- d[, c("date", "shock", "bt", "rate_chg"), drop = FALSE]
out$series <- "beckers_au"
row.names(out) <- NULL
stopifnot(identical(out$date, seq(as.Date("1994-01-01"),
                                  as.Date("2018-10-01"), by = "quarter")))

class(out) <- c("mp_shock", "data.frame")
attr(out, "series") <- "beckers_au"
attr(out, "frequency") <- "quarterly"
attr(out, "units") <- "percentage points"
attr(out, "source_doi") <- "10.47688/rdp2020-01"
attr(out, "source_url") <- "https://www.rba.gov.au/publications/rdp/2020/2020-01/"
attr(out, "license") <- "CC BY 4.0 (RBA)"
attr(out, "downloaded") <- as.Date("2026-04-18") # date of the zip

beckers_au <- out

stopifnot(nrow(beckers_au) > 50)
if (!dir.exists("data")) dir.create("data")
save(beckers_au, file = "data/beckers_au.rda", compress = "xz", version = 3)

message(sprintf("beckers_au: %d obs, %s to %s",
                nrow(beckers_au),
                format(min(beckers_au$date)),
                format(max(beckers_au$date))))
