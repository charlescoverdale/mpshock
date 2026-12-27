#' Cumulate a shock series
#'
#' Computes running sums of a shock series. With `window = NULL`, returns
#' the full cumulative sum. With a finite `window`, returns a rolling
#' window sum of the last `window` observations.
#'
#' @param shock An `mp_shock` object from [mp_shock()].
#' @param window Integer, the rolling window length in observations. If
#'   `NULL` (default), computes the full cumulative sum.
#'
#' @details
#' **Order.** The sums follow the dates, whatever the order of the rows.
#'
#' **NA handling.** `NA` in a shock marks a meeting with no value at source
#' (see [mp_shock()]). The full cumulative sum is `NA` in that month and
#' then carries on from the shocks that were observed, so later values leave
#' the missing meeting out. A rolling sum is `NA` whenever any month in its
#' window is `NA`. The first `window - 1` rolling sums cover only the
#' observations available so far.
#'
#' @return A data frame with the same rows as `shock` and a new column
#'   `shock_cum` (full cumulative) or `shock_roll` (rolling window). Other
#'   columns are preserved.
#'
#' @examples
#' cum <- mp_cumulate(mp_shock("nakamura_steinsson"))
#' head(cum)
#'
#' roll <- mp_cumulate(mp_shock("nakamura_steinsson"), window = 12)
#' head(roll, 15)
#'
#' @export
mp_cumulate <- function(shock, window = NULL) {
  if (!inherits(shock, "mp_shock")) {
    cli::cli_abort("{.arg shock} must be an {.cls mp_shock} object.")
  }
  if (!"shock" %in% names(shock)) {
    cli::cli_abort("{.arg shock} must contain a column named {.val shock}.")
  }
  check_one_series(shock)

  by_date <- order(shock$date)
  x <- shock$shock[by_date]

  if (is.null(window)) {
    # A missing meeting is unknown, not zero, but must not wipe out the rest
    total <- cumsum(ifelse(is.na(x), 0, x))
    total[is.na(x)] <- NA_real_
    shock$shock_cum[by_date] <- total
  } else {
    if (!is.numeric(window) || length(window) != 1L || window < 1L ||
        window != round(window)) {
      cli::cli_abort("{.arg window} must be a single positive integer.")
    }
    roll <- numeric(length(x))
    for (i in seq_along(x)) {
      lo <- max(1L, i - window + 1L)
      roll[i] <- sum(x[lo:i])
    }
    shock$shock_roll[by_date] <- roll
  }

  shock
}
