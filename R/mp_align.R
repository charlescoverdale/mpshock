#' Align a shock series to a target data frame by date
#'
#' Left-joins a shock series onto a target data frame by the month of its
#' date column, so a panel dated at the end of the month lines up as well
#' as one dated at the start. Target rows with no match receive `NA` in the
#' shock column. Use this to line a shock series up with a macro panel
#' before running impulse responses or local projections.
#'
#' @param shock An `mp_shock` object from [mp_shock()].
#' @param target A data frame containing a date column.
#' @param by Character(1). The name of the date column in `target`: a
#'   `Date`, a date-time, or text in YYYY-MM-DD format. Defaults to
#'   `"date"`.
#' @param fill_zero Logical(1). If `TRUE`, target rows that fall inside the
#'   span of the series but have no observation get `0` in the shock columns
#'   instead of `NA`. This happens when you have dropped months from the
#'   series, or join a quarterly series to a monthly panel, which moves its
#'   shocks: see Details. Defaults to `FALSE`. Details also says what is never
#'   filled.
#'
#' @details
#' **Matching.** Every target row in a month gets that month's value.
#' [beckers_au] and the output of [mp_to_quarterly()] are dated by the first
#' month of the quarter, so date a quarterly panel the same way. If no
#' target row matches, the function warns.
#'
#' **Quarterly and yearly data.** A monthly shock joined to rows that are three
#' or twelve months apart gives each row the value of its own month, and leaves
#' the months in between out. That is rarely what you want, so the function
#' warns. Bring the shock to quarters first with [mp_to_quarterly()], which adds
#' shocks up and averages interest rates such as the shadow rate in [wu_xia]. For
#' years, do the same by hand.
#'
#' **A quarterly series in a monthly panel.** The shock goes to the first month
#' of the quarter, because that is its date. The decision came later: [beckers_au]
#' is measured at a meeting in the second month of the quarter since 2000, and in
#' the third before that. An impulse response by month would then start before the
#' decision. The function warns. Move the dates of the series to the month of the
#' meeting first, as in the example.
#'
#' **What `fill_zero` leaves as `NA`.** Every row, if the series is quarterly and
#' no row matches it. Otherwise, rows outside the span of the series; months the series itself records as `NA`, because the source has no
#' value for that meeting (see [mp_shock()]); columns that are not shocks
#' (`shadow_rate` and `effr` in [wu_xia], `rate_chg` in [beckers_au] and the
#' running totals from [mp_cumulate()]); and every column already in
#' `target`.
#'
#' @return `target`, with its rows and their order unchanged, plus a `shock`
#'   column and any other numeric columns of the series under their own names.
#'   If `target` already has a column of that name, the new one is prefixed
#'   with the series name, for example `gss_target_shock`.
#'
#' @examples
#' panel <- data.frame(
#'   date = seq(as.Date("2010-01-01"), as.Date("2010-06-01"), by = "month"),
#'   gdp_growth = rnorm(6)
#' )
#' aligned <- mp_align(mp_shock("nakamura_steinsson"), panel)
#' head(aligned)
#'
#' # A second series does not overwrite the first
#' mp_align(mp_shock("bauer_swanson"), aligned)
#'
#' # A quarterly series by month: date it by the meeting, here the second month
#' au <- mp_shock("beckers_au", start = "2000-01-01")
#' au$date <- seq(as.Date("2000-02-01"), by = "3 months", length.out = nrow(au))
#' months <- data.frame(date = seq(as.Date("2008-09-01"), as.Date("2008-12-01"),
#'                                 by = "month"))
#' mp_align(au, months, fill_zero = TRUE)
#'
#' @export
mp_align <- function(shock, target, by = "date", fill_zero = FALSE) {
  if (!inherits(shock, "mp_shock")) {
    cli::cli_abort("{.arg shock} must be an {.cls mp_shock} object from {.fn mp_shock}.")
  }
  if (!is.data.frame(target)) {
    cli::cli_abort("{.arg target} must be a data frame.")
  }
  if (!by %in% names(target)) {
    cli::cli_abort("Column {.val {by}} not found in {.arg target}.")
  }
  if (nrow(shock) == 0L) {
    cli::cli_abort("{.arg shock} has no rows.")
  }
  target[[by]] <- validate_date(target[[by]], by)

  month_id <- function(x) {
    x <- as.POSIXlt(x)
    12L * x$year + x$mon
  }
  shock_month <- month_id(shock$date)
  target_month <- month_id(target[[by]])
  check_one_series(shock)

  row <- match(target_month, shock_month)
  if (length(row) > 0L && all(is.na(row))) {
    cli::cli_warn(c(
      "No row of {.arg target} matches a month in {.arg shock}.",
      "i" = "The series has observations from {min(shock$date)} to {max(shock$date)}.",
      "i" = "Quarterly series are dated by the first month of the quarter."
    ))
  }

  # A quarterly observation covers three months, so the span of the series
  # runs past the month of its last row
  between <- diff(sort(shock_month))
  step <- if (length(between) > 0L) min(between) else 1L
  if (step %% 3L != 0L || any(between %% step != 0L)) {
    # Dated by its meetings, a quarterly series has uneven steps. It still has one
    # value a quarter, and most of them are three months apart
    usual <- as.integer(names(which.max(table(between))))
    quarterly <- length(between) > 0L && usual == 3L && !anyDuplicated(shock_month %/% 3L)
    step <- if (quarterly) 3L else 1L
  }

  # Rows a quarter or a year apart take one month each and skip the rest
  apart <- diff(sort(unique(target_month)))
  if (length(apart) > 0L && !all(is.na(row)) && min(apart) %% 3L == 0L &&
      min(apart) > step && all(apart %% min(apart) == 0L)) {
    every <- if (step == 1L) "month" else paste(step, "months")
    cli::cli_warn(c(
      "Rows of {.arg target} are {min(apart)} months apart, but {.arg shock} has a value every {every}.",
      "!" = "Each row gets the value for its own month only. The others are left out.",
      "i" = "To count them all, bring the shock to quarters first with {.fn mp_to_quarterly}, or to years by hand."
    ))
  }
  # The other way round: a quarter's shock lands in the quarter's first month
  if (step == 3L && all(shock_month %% 3L == 0L) && !all(is.na(row)) &&
      length(apart) > 0L && min(apart) < 3L) {
    cli::cli_warn(c(
      "{.arg shock} is quarterly, and each value goes to the first month of its quarter. The decision may have come later.",
      "i" = "If {.arg shock} was made with {.fn mp_to_quarterly}, use the monthly series. Otherwise date each value by the month of the meeting first: see {.help mp_align}."
    ))
  }

  # A quarter ends when the calendar says so, also if its value is dated by a meeting
  last <- max(shock_month)
  last <- if (step %% 3L == 0L) last - last %% step + step - 1L else last + step - 1L
  gap <- is.na(row) & !is.na(target_month) &
    target_month >= min(shock_month) & target_month <= last

  cols <- setdiff(names(shock), c("date", "series"))
  new_names <- cols
  clash <- cols %in% names(target)
  prefix <- paste(series_name(shock), collapse = "_")
  new_names[clash] <- paste0(prefix, "_", cols[clash])
  new_names <- make.unique(c(names(target), new_names), sep = "_")
  new_names <- new_names[-seq_along(target)]

  not_shocks <- c(.mp_level_cols, "rate_chg")
  for (i in seq_along(cols)) {
    value <- shock[[cols[i]]][row]
    # With no match at all, a quarterly series is dated differently from the target,
    # and zeros would hide the values it has
    if (isTRUE(fill_zero) && !(step >= 3L && all(is.na(row))) && is.numeric(value) && !cols[i] %in% not_shocks) {
      value[gap] <- 0
    }
    target[[new_names[i]]] <- value
  }

  target
}
