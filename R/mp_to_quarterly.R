#' Aggregate a monthly shock series to quarterly frequency
#'
#' Converts a monthly `mp_shock` object to quarterly observations using one
#' of three aggregation methods.
#'
#' @param shock An `mp_shock` object from [mp_shock()] at monthly frequency.
#' @param method Character(1). How to aggregate the shock columns. One of
#'   `"sum"` (the default, usual choice for additive shocks), `"mean"`
#'   (arithmetic mean of months in the quarter), or `"end"` (last month's
#'   value). Interest rate levels are averaged whatever the method.
#'
#' @details
#' **Method selection.** For identified shocks ([nakamura_steinsson],
#' [bauer_swanson], [jarocinski_karadi_mp], [miranda_agrippino_ricco]),
#' `"sum"` is the standard choice because the underlying objects are
#' additive surprises at FOMC events. `"mean"` is appropriate when the
#' dependent variable is itself a quarterly-average interest rate.
#'
#' **Levels.** `method` applies to shocks. Columns that hold a level, which
#' are `shadow_rate` and `effr` in [wu_xia] and the running totals from
#' [mp_cumulate()], are averaged over the quarter whatever the method,
#' because a sum of three interest rates is not an interest rate. For the
#' end-of-quarter shadow rate, keep the March, June, September and December
#' rows of the monthly series.
#'
#' **NA handling.** A quarter is `NA` if any of its months is `NA` (under
#' `"end"`, if its last month is). `NA` in a shock marks a meeting with no
#' value at source (see [mp_shock()]), so the quarter's total is not known: the
#' [nakamura_steinsson] shock is `NA` from 2008 Q3 to 2009 Q2, for example.
#' To add up the observed months instead, set the missing months to zero
#' first. Months before the start or after the end of the series are not
#' counted as missing, so the first and last quarters may cover fewer than
#' three months. Nor are months whose rows you have dropped, so do not remove
#' the `NA` rows before calling this function.
#'
#' @return A data frame with one row per quarter, containing a `date`
#'   column set to the first day of the quarter, the aggregated `shock`
#'   column, and the series identifier. If the months come from two series joined
#'   end to end, each quarter has the name of its own months, and both names if it
#'   has months of both. Class `c("mp_shock",
#'   "data.frame")`, with the attributes of `shock` and
#'   `frequency = "quarterly"`.
#'
#' @examples
#' ns_q <- mp_to_quarterly(mp_shock("nakamura_steinsson"), method = "sum")
#' head(ns_q)
#'
#' @export
mp_to_quarterly <- function(shock, method = c("sum", "mean", "end")) {
  if (!inherits(shock, "mp_shock")) {
    cli::cli_abort("{.arg shock} must be an {.cls mp_shock} object.")
  }
  method <- match.arg(method)
  if (nrow(shock) == 0L) {
    cli::cli_abort("{.arg shock} has no rows.")
  }
  check_one_series(shock)

  numeric_cols <- setdiff(
    names(shock)[vapply(shock, is.numeric, logical(1))],
    "date"
  )
  if (length(numeric_cols) == 0L) {
    cli::cli_abort("No numeric columns found to aggregate.")
  }

  quarter_start <- as.Date(
    paste0(
      format(shock$date, "%Y"), "-",
      sprintf("%02d", ((as.integer(format(shock$date, "%m")) - 1L) %/% 3L) * 3L + 1L),
      "-01"
    )
  )

  # Sort by date so that "end" picks the last month, not the last row
  monthly <- as.data.frame(shock)[order(shock$date), , drop = FALSE]
  quarter_start <- sort(quarter_start)
  aggregate_cols <- function(cols, fun) {
    stats::aggregate(monthly[, cols, drop = FALSE],
                     by = list(date = quarter_start), FUN = fun)
  }
  out <- aggregate_cols(numeric_cols, switch(method,
    sum  = sum,
    mean = mean,
    end  = function(x) x[length(x)]
  ))
  level_cols <- intersect(numeric_cols, .mp_level_cols)
  if (length(level_cols) > 0L) {
    out[level_cols] <- aggregate_cols(level_cols, mean)[level_cols]
  }
  # One series can carry on where another stops, so each quarter gets the name of
  # its own months
  out$series <- if (is.null(monthly[["series"]])) series_name(shock)[1L] else {
    as.vector(tapply(as.character(monthly[["series"]]), quarter_start,
                     function(x) paste(unique(x), collapse = " + ")))
  }
  out <- out[, c("date", numeric_cols, "series"), drop = FALSE]
  row.names(out) <- NULL

  class(out) <- c("mp_shock", "data.frame")
  out <- copy_provenance(out, shock)
  attr(out, "frequency") <- "quarterly"
  out
}
