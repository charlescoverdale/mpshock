# Build data/hambur_haque_au.rda
#
# Source: Hambur, J., & Haque, Q. (2024). "Can we Use High-Frequency Data to
# Better Understand the Effects of Monetary Policy and its Communication? Yes
# and No!" Economic Record 100(328): 3-43. DOI 10.1111/1475-4932.12786.
# First issued as Reserve Bank of Australia Research Discussion Paper 2023-04,
# "Can We Use High-frequency Yield Data ...".
#
# Data: RBA supplementary ZIP at
# https://www.rba.gov.au/publications/rdp/2023/2023-04/
#   rdp-2023-04-supplementary-information.zip
# License: Creative Commons Attribution 4.0 International
# (https://www.rba.gov.au/copyright/).
#
# The baseline monthly shock decomposition has three components per RBA
# cash-rate decision:
# * action (exp_pc1): current-meeting cash-rate surprise
# * path   (exp_pc2): forward-guidance surprise
# * term_premium (tp_dir_pc1): long-end term-premium surprise
# The authors' term structure model splits the yield changes around each Board
# meeting into changes in expected short rates and in term premia (see
# Code_for_HF_shock_through_ACM1_baseline.m in the zip). Action and path are two
# rotated principal components of the first; term_premium is the main component
# of the part of the second that action and path do not explain.
#
# The columns of pc_yield_baseline.csv are raw component scores. Their sign and
# scale are arbitrary, and the authors' code takes yields before minus yields
# after, so a positive action or path score is an easing. Figure 5 of the RDP
# publishes what each component contributed to four interest rates, in
# percentage points with positive meaning tightening. The scale factors below
# are derived from that figure, using for each component the rate it moves
# most: the 1-month OIS rate for action, the 2-year yield for path and the
# 10-year yield for term_premium.

library(readxl)

hh_zip <- "data-raw/hambur_haque_au.zip"
raw_csv <- "data-raw/hambur_haque_extract/pc_yield_baseline.csv"
stopifnot(file.exists(raw_csv), file.exists(hh_zip))

d <- read.csv(raw_csv, stringsAsFactors = FALSE, header = TRUE)
# Column 1 is DD/MM/YYYY; column 2 is YYYYmM (monthly label). Use the
# first for precision, parse as Date.
names(d)[1] <- "raw_date"
names(d)[2] <- "period"
d$date <- as.Date(format(as.Date(d$raw_date, format = "%d/%m/%Y"), "%Y-%m-01"))

# Keep rows with valid date and non-missing components
d$action       <- as.numeric(d$exp_pc1)
d$path         <- as.numeric(d$exp_pc2)
d$term_premium <- as.numeric(d$tp_dir_pc1)
# A row that does not parse is a fault, not something to drop
stopifnot(!anyNA(d[c("date", "action", "path", "term_premium")]),
          !is.unsorted(d$date),
          identical(range(d$date), as.Date(c("2001-04-01", "2019-12-01"))))

# Scale factors, percentage points per unit of score. Figure 5 is quarterly
# (quarter-end dates), so compare it with quarterly sums of the scores.
unzip(hh_zip, files = "rdp-2023-04-graph-data.xlsx", exdir = tempdir())
fig5_path <- file.path(tempdir(), "rdp-2023-04-graph-data.xlsx")
fig5_names <- unlist(read_excel(fig5_path, sheet = "Figure 5",
                                range = "A12:M12", col_names = FALSE))
fig5_rates <- unlist(read_excel(fig5_path, sheet = "Figure 5",
                                range = "A11:M11", col_names = FALSE))
fig5 <- read_excel(fig5_path, sheet = "Figure 5", skip = 13,
                   col_names = FALSE)
stopifnot(
  identical(unname(fig5_names[c(2, 6, 13)]), c("Action", "Path", "Premia")),
  identical(unname(fig5_rates[c(2, 5, 11)]),
            c("1-month OIS", "2-year yield", "10-year yield"))
)
quarter_id <- function(x) paste(format(x, "%Y"), quarters(x))
fig5_quarter <- quarter_id(as.Date(fig5[[1]]))
to_pp <- function(score, published) {
  total <- tapply(score, quarter_id(d$date), sum)
  y <- published[match(names(total), fig5_quarter)]
  fit <- lm(y ~ 0 + total)
  # The figure is an exact multiple of the scores; anything else means the
  # wrong column was matched.
  stopifnot(length(y) >= 70, max(abs(residuals(fit))) < 1e-6)
  unname(coef(fit))
}
scale_pp <- c(
  action       = to_pp(d$action, fig5[[2]]),
  path         = to_pp(d$path, fig5[[6]]),
  term_premium = to_pp(d$term_premium, fig5[[13]])
)
d$action       <- d$action * scale_pp[["action"]]
d$path         <- d$path * scale_pp[["path"]]
d$term_premium <- d$term_premium * scale_pp[["term_premium"]]

# Aggregate to monthly (in case multiple RBA events fell in one month)
agg <- aggregate(
  cbind(action, path, term_premium) ~ date,
  data = d,
  FUN = sum
)

# Pad the sequence. The RBA Board met every month except January, so a January
# is zero and any other month without a value is a meeting missing at source.
monthly_seq <- seq(min(agg$date), max(agg$date), by = "month")
out <- data.frame(date = monthly_seq, stringsAsFactors = FALSE)
m <- match(agg$date, out$date)
empty <- ifelse(format(out$date, "%m") == "01", 0, NA_real_)
out$action       <- empty
out$path         <- empty
out$term_premium <- empty
out$action[m]       <- agg$action
out$path[m]         <- agg$path
out$term_premium[m] <- agg$term_premium
out$shock <- out$action
out$series <- "hambur_haque_au"
out <- out[, c("date", "shock", "action", "path", "term_premium", "series"),
           drop = FALSE]
row.names(out) <- NULL

class(out) <- c("mp_shock", "data.frame")
attr(out, "series") <- "hambur_haque_au"
attr(out, "frequency") <- "monthly"
attr(out, "units") <- "percentage points"
attr(out, "source_doi") <- "10.1111/1475-4932.12786"
attr(out, "source_url") <- "https://www.rba.gov.au/publications/rdp/2023/2023-04/"
attr(out, "license") <- "CC BY 4.0 (RBA)"
attr(out, "downloaded") <- as.Date("2026-04-18") # date of the zip

hambur_haque_au <- out

stopifnot(nrow(hambur_haque_au) > 100)
if (!dir.exists("data")) dir.create("data")
save(hambur_haque_au, file = "data/hambur_haque_au.rda",
     compress = "xz", version = 3)

message(sprintf("hambur_haque_au: scale %s",
                paste(names(scale_pp), signif(scale_pp, 6), collapse = ", ")))
message(sprintf("hambur_haque_au: %d obs, %s to %s",
                nrow(hambur_haque_au),
                format(min(hambur_haque_au$date)),
                format(max(hambur_haque_au$date))))
