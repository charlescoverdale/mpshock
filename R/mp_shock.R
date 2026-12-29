#' Load a monetary policy shock series
#'
#' Loads a named shock series bundled with the package as a tidy data frame
#' with class `mp_shock`. Optionally filters by date range.
#'
#' @param series Character(1). Name of the series. See [mp_list()] for
#'   available series.
#' @param start,end Optional `Date` or character (YYYY-MM-DD) filters on
#'   the returned series. If `NULL`, returns the full bundled span. Text
#'   that puts the day or month first is an error. Each observation is dated
#'   by the first day of its month or quarter, so `start = "2008-01-15"`
#'   leaves January 2008 out. A window with no observations gives a warning.
#'
#' @return A data frame with class `c("mp_shock", "data.frame")` and
#'   columns:
#' * `date`: `Date`, first day of the observation month (of the quarter for
#'   [beckers_au]).
#' * `shock`: `numeric`, the shock value (see [mp_source()] and the
#'   per-series help files for units and scaling conventions).
#' * `series`: `character`, the series identifier.
#'
#' The object also has attributes: `series`, `frequency`, `units`,
#' `source_doi`, `source_url`, `license` and `downloaded` (the date of the
#' source file). They stay with it through filtering, [mp_cumulate()] and
#' [mp_to_quarterly()]; read one with `attr(x, "units")`.
#'
#' Some series carry additional columns. [bauer_swanson] returns
#' `mps_raw` alongside `shock` (the orthogonalised surprise);
#' [miranda_agrippino_ricco] returns `info`; [wu_xia] returns
#' `shadow_rate` and `effr`; [ukmpd] returns `path` and `qe`;
#' [hambur_haque_au] returns `action`, `path` and `term_premium`;
#' [beckers_au] returns `bt` and `rate_chg`.
#'
#' @details
#' **Aggregation.** All event-study series ([nakamura_steinsson],
#' [bauer_swanson], [gss_target], [gss_path], [jarocinski_karadi_mp],
#' [jarocinski_karadi_cbi], [miranda_agrippino_ricco], [ukmpd] and
#' [hambur_haque_au]) are at monthly frequency: the surprises of a calendar
#' month are added up, and months with no announcement are zero. The exception
#' is [cesa_bianchi_uk], whose authors follow Gertler and Karadi (2015) and
#' spread each surprise over two months according to the day of the meeting.
#'
#' **Missing meetings.** Zero means that there was no announcement in the
#' month, except in [cesa_bianchi_uk] (see below). `NA` means that there was one
#' but the source has no value for it.
#' [nakamura_steinsson], [gss_target], [gss_path], [ukmpd] and
#' [hambur_haque_au] have such months; each help page lists them. The other
#' monthly series are published by their authors as monthly files, and any
#' zeros in them are the authors' own. A few of those are announcements that
#' the authors leave out: September 2001 in [bauer_swanson], for example.
#'
#' All 14 zeros in [cesa_bianchi_uk] are months in which the Bank of England did
#' announce a decision, October 2008 among them. A month that is not missing can
#' still lack a meeting: in four months, January 2001 among them,
#' [nakamura_steinsson] holds one announcement and leaves out another. Its help
#' page lists them.
#'
#' To leave months without a meeting out of an estimation, recode their
#' zeros as `NA` after loading. Do not do this with [cesa_bianchi_uk]: it would
#' throw away 14 months that had one.
#'
#' **Scaling.** Units differ across series. [nakamura_steinsson] is
#' rescaled to one-year nominal Treasury-yield equivalents; [gss_target]
#' and [gss_path] are in standard deviations; [bauer_swanson] and most
#' others are in percentage points. See each series' help file.
#'
#' @seealso [mp_list()], [mp_source()], [mp_align()], [mp_to_quarterly()].
#'
#' @examples
#' ns <- mp_shock("nakamura_steinsson")
#' head(ns)
#'
#' # Filter to a specific window
#' ns_gfc <- mp_shock("nakamura_steinsson",
#'                    start = "2007-01-01", end = "2009-12-31")
#'
#' @export
mp_shock <- function(series, start = NULL, end = NULL) {
  validate_series(series)
  dat <- .mp_load_raw(series)

  if (!is.null(start)) {
    start <- validate_bound(start, "start")
    dat <- dat[dat$date >= start, , drop = FALSE]
  }
  if (!is.null(end)) {
    end <- validate_bound(end, "end")
    dat <- dat[dat$date <= end, , drop = FALSE]
  }
  row.names(dat) <- NULL
  if (nrow(dat) == 0L) {
    span <- range(.mp_load_raw(series)$date)
    cli::cli_warn(c(
      "No observations of {.val {series}} in this window.",
      "i" = "The series runs from {span[1]} to {span[2]}."
    ))
  }

  dat
}
