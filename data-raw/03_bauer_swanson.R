# Build data/bauer_swanson.rda
#
# Source: Bauer, M. D., & Swanson, E. T. (2023). "A Reassessment of Monetary
# Policy Surprises and High-Frequency Identification." NBER Macroeconomics
# Annual 37: 87-155. DOI: 10.1086/723574
#
# Data maintained by the Federal Reserve Bank of San Francisco at
# https://www.frbsf.org/research-and-insights/data-and-indicators/
# monetary-policy-surprises/. The Bank's site policies allow reproduction that
# is credited to it and not for private gain:
# https://www.frbsf.org/site-policies
#
# The bundled series is the monthly orthogonalised monetary policy surprise
# (MPS_ORTH), which removes predictability from public economic information
# available before the FOMC meeting. This is the headline series used in
# the paper's impulse response exercises.
#
# Columns:
# * shock:     MPS_ORTH, orthogonalised monetary policy surprise (pp)
# * mps_raw:   MPS, raw high-frequency surprise summed within the month (pp)
# * date:      first day of the calendar month
# * series:    "bauer_swanson"

library(readxl)

raw_xlsx <- "data-raw/bauer_swanson.xlsx"
stopifnot(file.exists(raw_xlsx))

d <- readxl::read_excel(raw_xlsx, sheet = "Monthly (update 2023)",
                        col_names = TRUE)

d$date <- as.Date(sprintf("%d-%02d-01", as.integer(d$Year),
                          as.integer(d$Month)))
d$shock <- as.numeric(d$MPS_ORTH)
d$mps_raw <- as.numeric(d$MPS)
d$series <- "bauer_swanson"

# One row for every month; a row that does not parse is a fault, not something
# to drop
stopifnot(!anyNA(d$shock), !anyNA(d$mps_raw),
          identical(d$date, seq(as.Date("1988-02-01"), as.Date("2023-12-01"),
                                by = "month")))

# The help page says how the authors get MPS_ORTH: the residual from one
# regression on all 300 months with an announcement, March to December 2020
# included, although their notes say that those months are left out
x <- c("NFP_SURP", "NFP_12M", "SP500_3M", "SLOPE_3M", "BCOM_3M", "TR_SKEW")
reg <- as.data.frame(lapply(d[c("MPS", "MPS_ORTH", x)], as.numeric))
met <- !is.na(reg$SLOPE_3M)
covid <- d$date >= as.Date("2020-03-01") & d$date <= as.Date("2020-12-01")
gap <- function(use) {
  fit <- lm(reformulate(x, "MPS"), reg[use, ])
  abs(reg$MPS - predict(fit, reg) - reg$MPS_ORTH)[met & !covid]
}
stopifnot(sum(met) == 300L, all(reg$MPS_ORTH[!met] == 0), max(gap(met)) < 1e-12,
          round(max(gap(met & !covid)), 2) == 0.04)

out <- d[, c("date", "shock", "mps_raw", "series"), drop = FALSE]
row.names(out) <- NULL

class(out) <- c("mp_shock", "data.frame")
attr(out, "series") <- "bauer_swanson"
attr(out, "frequency") <- "monthly"
attr(out, "units") <- "percentage points"
attr(out, "source_doi") <- "10.1086/723574"
attr(out, "source_url") <- "https://www.frbsf.org/research-and-insights/data-and-indicators/monetary-policy-surprises/"
attr(out, "license") <- "Federal Reserve Bank of San Francisco; non-commercial reproduction with credit"
attr(out, "downloaded") <- as.Date("2026-04-18") # date of the workbook

bauer_swanson <- out

stopifnot(nrow(bauer_swanson) > 100)
stopifnot(inherits(bauer_swanson$date, "Date"))

if (!dir.exists("data")) dir.create("data")
save(bauer_swanson, file = "data/bauer_swanson.rda",
     compress = "xz", version = 3)

message(sprintf(
  "bauer_swanson: %d obs, %s to %s, MPS_ORTH range [%.4f, %.4f]",
  nrow(bauer_swanson),
  format(min(bauer_swanson$date)),
  format(max(bauer_swanson$date)),
  min(bauer_swanson$shock, na.rm = TRUE),
  max(bauer_swanson$shock, na.rm = TRUE)
))
