# Build data/ukmpd.rda
#
# Source: Braun, R., Miranda-Agrippino, S., & Saha, T. (2025). "Measuring
# Monetary Policy in the UK: The UK Monetary Policy Event-Study Database."
# Journal of Monetary Economics 149.
# Working paper: Bank of England Staff Working Paper No. 1050 (2023).
#
# Data: BoE-hosted UKMPD workbook at
# https://www.bankofengland.co.uk/-/media/boe/files/working-paper/2023/
# measuring-monetary-policy-in-the-uk-the-ukmpesd.xlsx
#
# The UKMPD is the UK equivalent of the GSS (2005) / Swanson (2021)
# three-factor decomposition of high-frequency monetary policy surprises
# around Bank of England MPC announcements. Factors are: Target (current
# Bank Rate surprise), Path (short-term forward-rate guidance), and QE
# (long-end asset-purchase effect). Event-level factors are aggregated to
# monthly by summation; months with no MPC announcement are coded zero, and
# months whose only announcement has no data in the workbook are NA.

library(readxl)

raw_xlsx <- "data-raw/ukmpd.xlsx"
stopifnot(file.exists(raw_xlsx))

d <- readxl::read_excel(raw_xlsx, sheet = "factors", col_names = TRUE)
d$Datetime <- as.Date(d$Datetime)
d$isMPC <- as.integer(d$isMPC)
d$Target <- as.numeric(d$Target)
d$Path <- as.numeric(d$Path)
d$QE <- as.numeric(d$QE)

# Every event must have a date, a type and three factors: a row that does not
# parse is a fault, not something to drop
stopifnot(!anyNA(d[c("Datetime", "isMPC", "Target", "Path", "QE")]))

# Units. The factors are scaled so that Target moves the first three-month
# sterling future one for one, Path the fourth and QE the 10-year gilt yield.
events <- readxl::read_excel(raw_xlsx, sheet = "surprises", na = c("", "NA"))
stopifnot(identical(as.Date(events$Datetime), d$Datetime))
effect <- function(asset, factor) {
  coef(lm(as.numeric(events[[asset]]) ~ Target + Path + QE, data = d))[[factor]]
}
stopifnot(
  abs(effect("FSScm1", "Target") - 1) < 0.03,
  abs(effect("FSScm4", "Path") - 1) < 0.03,
  abs(effect("GB10YT=RR", "QE") - 1) < 0.03
)

# Keep MPC-announcement rows
mpc <- d[d$isMPC == 1L, , drop = FALSE]

# Aggregate to monthly: sum within calendar month, zero for no-meeting months
first_date <- min(mpc$Datetime, na.rm = TRUE)
last_date  <- max(mpc$Datetime, na.rm = TRUE)
monthly_seq <- seq(
  as.Date(format(first_date, "%Y-%m-01")),
  as.Date(format(last_date, "%Y-%m-01")),
  by = "month"
)

mpc$month_start <- as.Date(format(mpc$Datetime, "%Y-%m-01"))
agg_target <- aggregate(Target ~ month_start, data = mpc, FUN = sum, na.rm = TRUE)
agg_path   <- aggregate(Path   ~ month_start, data = mpc, FUN = sum, na.rm = TRUE)
agg_qe     <- aggregate(QE     ~ month_start, data = mpc, FUN = sum, na.rm = TRUE)

out <- data.frame(
  date = monthly_seq,
  shock = 0,
  path = 0,
  qe = 0,
  stringsAsFactors = FALSE
)
out$shock[match(agg_target$month_start, out$date)] <- agg_target$Target
out$path[match(agg_path$month_start,   out$date)]  <- agg_path$Path
out$qe[match(agg_qe$month_start,       out$date)]  <- agg_qe$QE

# The workbook's readme sheet lists MPC announcements it has no data for:
# 9 July 1998, 8 March 2001, 10 April 2003, 11 March 2020 and the May, August
# and November 2020 announcements. March 2020 has two others, so it keeps
# their sum; the rest have no other announcement in the month.
no_value <- as.Date(c("1998-07-01", "2001-03-01", "2003-04-01",
                      "2020-05-01", "2020-08-01", "2020-11-01"))
stopifnot(!no_value %in% mpc$month_start)
out[out$date %in% no_value, c("shock", "path", "qe")] <- NA_real_
out$series <- "ukmpd"

class(out) <- c("mp_shock", "data.frame")
attr(out, "series") <- "ukmpd"
attr(out, "frequency") <- "monthly"
attr(out, "units") <- "percentage points"
attr(out, "source_doi") <- "10.1016/j.jmoneco.2024.103645"
attr(out, "source_url") <- "https://www.bankofengland.co.uk/working-paper/2023/measuring-monetary-policy-in-the-uk-ukmpd"
attr(out, "license") <- "Copyright Bank of England, built on LSEG data; re-use beyond personal or internal non-commercial use needs the Bank's permission"
attr(out, "downloaded") <- as.Date("2026-12-19") # date of the workbook

ukmpd <- out

stopifnot(nrow(ukmpd) > 100)
if (!dir.exists("data")) dir.create("data")
save(ukmpd, file = "data/ukmpd.rda", compress = "xz", version = 3)

message(sprintf("ukmpd: %d obs, %s to %s", nrow(ukmpd),
                format(min(ukmpd$date)), format(max(ukmpd$date))))
