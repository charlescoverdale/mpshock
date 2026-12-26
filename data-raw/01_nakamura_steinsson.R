# Build data/nakamura_steinsson.rda
#
# Source: Nakamura, E., & Steinsson, J. (2018). High-Frequency Identification
# of Monetary Non-Neutrality. Quarterly Journal of Economics 133(3): 1283-1330.
# DOI: 10.1093/qje/qjy004
#
# Replication archive: Harvard Dataverse doi:10.7910/DVN/HZOXKN
# License: CC0 1.0 Universal (public domain dedication). Bundleable.
#
# The relevant file inside the archive is
# Replication_Online/Matlab/Structural/data/dataForMatlabAltEstTick.csv
# which contains per-FOMC-event observations including the
# `path_intra_wide` column, i.e. the Nakamura-Steinsson "policy news shock":
# the first principal component of five interest-rate futures surprises in a
# 30-minute window around FOMC announcements.
#
# This script takes that FOMC-event file, keeps only rows with FOMCused == 1
# (the scheduled FOMC announcements used in the paper), and aggregates the
# shocks to monthly frequency by summing within calendar months. Months with
# no FOMC announcement get a zero; months with an announcement that the
# authors leave out get NA. Dates are set to the first day of the month.
# Units are percentage points (matching the paper's Table 2).

library(utils)

# Inputs. The replication archive is 9 MB and is not in git: download it from
# the Dataverse page above and save it as data-raw/ns_replication.zip.
ns_zip <- "data-raw/ns_replication.zip"
stopifnot(file.exists(ns_zip))
read_ns <- function(path) {
  read.csv(unz(ns_zip, file.path("Replication_Online", path)),
           stringsAsFactors = FALSE)
}

raw <- read_ns("Matlab/Structural/data/dataForMatlabAltEstTick.csv")

# Parse Stata dmy date ("04jan2000")
raw$date <- as.Date(raw$date_daily, format = "%d%b%Y")
if (anyNA(raw$date)) {
  stop("Date parsing produced NAs; inspect raw$date_daily")
}

# Keep the FOMC days in the authors' baseline sample. The published shock is
# `path_intra_wide` (30-minute window); `path` is the one-day-window version
# (see the comments in the authors' OLS.do and OLSBlueChip.do).
fomc <- raw[raw$FOMCused == 1, c("date", "path_intra_wide"), drop = FALSE]
names(fomc)[2] <- "shock"
fomc$shock <- as.numeric(fomc$shock)

# Every meeting must equal the series the authors publish on their own page
published <- tempfile(fileext = ".xlsx")
download.file(
  "https://eml.berkeley.edu/~jsteinsson/papers/PolicyNewsShocksWeb.xlsx",
  published, mode = "wb", quiet = TRUE
)
published <- readxl::read_excel(published, sheet = "PolicyNewsShocks")
published$date <- as.Date(sprintf("%d-%02d-%02d", published$year,
                                  published$month, published$day))
stopifnot(
  setequal(published$date, fomc$date),
  max(abs(published$policy_news_shock[match(fomc$date, published$date)] -
            fomc$shock)) < 1e-6
)

# Aggregate to monthly frequency: sum of shocks in each calendar month
first_date <- min(fomc$date, na.rm = TRUE)
last_date  <- max(fomc$date, na.rm = TRUE)
month_seq <- seq(
  as.Date(format(first_date, "%Y-%m-01")),
  as.Date(format(last_date, "%Y-%m-01")),
  by = "month"
)

fomc$month_start <- as.Date(format(fomc$date, "%Y-%m-01"))
agg <- aggregate(shock ~ month_start, data = fomc, FUN = sum, na.rm = TRUE)

# A month is zero only if the FOMC announced nothing in it. The authors leave
# out July 2008 to June 2009 and unscheduled meetings, so months in which the
# FOMC met and issued a statement but the source has no value are NA.
meetings <- read_ns("Stata/Data_Orig/FOMCmeetings.csv")
meetings$date <- as.Date(meetings$date, format = "%m/%d/%Y")
announced <- as.Date(format(meetings$date[meetings$statement == "1"],
                            "%Y-%m-01"))

out <- data.frame(date = month_seq, shock = 0, stringsAsFactors = FALSE)
out$shock[out$date %in% announced] <- NA_real_
m <- match(agg$month_start, out$date)
out$shock[m] <- agg$shock
out$series <- "nakamura_steinsson"

# Class + package-style attributes
class(out) <- c("mp_shock", "data.frame")
attr(out, "series") <- "nakamura_steinsson"
attr(out, "frequency") <- "monthly"
attr(out, "units") <- "percentage points"
attr(out, "source_doi") <- "10.1093/qje/qjy004"
attr(out, "source_url") <- "https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/HZOXKN"
attr(out, "license") <- "CC0 1.0 Universal"
attr(out, "downloaded") <- as.Date("2026-04-18") # date of the archive

nakamura_steinsson <- out

# Sanity checks
stopifnot(nrow(nakamura_steinsson) >= 100)
stopifnot(all(c("date", "shock", "series") %in% names(nakamura_steinsson)))
stopifnot(inherits(nakamura_steinsson$date, "Date"))
stopifnot(is.numeric(nakamura_steinsson$shock))

# Save
if (!dir.exists("data")) dir.create("data")
save(nakamura_steinsson, file = "data/nakamura_steinsson.rda",
     compress = "xz", version = 3)

message(sprintf(
  "nakamura_steinsson: %d obs, %s to %s, %d missing, sum of shock = %.4f",
  nrow(nakamura_steinsson),
  format(min(nakamura_steinsson$date)),
  format(max(nakamura_steinsson$date)),
  sum(is.na(nakamura_steinsson$shock)),
  sum(nakamura_steinsson$shock, na.rm = TRUE)
))
