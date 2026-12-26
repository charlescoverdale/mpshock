#' Load a monetary policy shock series
#'
#' Loads a named shock series bundled with the package as a tidy data frame
#' with class `mp_shock`. Optionally filters by date range.
#'
#' @param series Character(1). Name of the series. See [mp_list()] for
#'   available series.
#' @param start,end Optional `Date` or character (YYYY-MM-DD) filters on
#'   the returned series. If `NULL`, returns the full bundled span. Text
#'   that puts the day or month first is an error.
#'
#' @return A data frame with class `c("mp_shock", "data.frame")` and
#'   columns:
#' * `date`: `Date`, first day of the observation month.
#' * `shock`: `numeric`, the shock value in the units published by the
#'   source (see [mp_source()] and the per-series help files for units
#'   and scaling conventions).
#' * `series`: `character`, the series identifier.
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
#' [jarocinski_karadi_cbi], [miranda_agrippino_ricco]) are bundled at
#' monthly frequency by summing FOMC-event-level surprises within each
#' calendar month. Months with no FOMC announcement are coded zero, as in
#' the monthly files that Jarocinski and Karadi publish. Gertler and Karadi
#' (2015) do something different: they spread each surprise over the
#' following month according to the day of the meeting, then average within
#' the month.
#'
#' **Missing meetings.** Zero means that there was no announcement in the
#' month. `NA` means that there was one but the source has no value for it.
#' [nakamura_steinsson], [gss_target], [gss_path], [ukmpd] and
#' [hambur_haque_au] have such months; each help page lists them. The other
#' monthly series are published by their authors as monthly files, and any
#' zeros in them are the authors' own.
#'
#' Bu, Rogers, and Wu (2021, *Journal of Monetary Economics* 118) argue
#' that no-meeting months should be coded `NA` rather than zero when
#' estimating proxy-SVAR or LP-IV models, to avoid downward-biased
#' variance in weak-instrument F-statistics. `mpshock` does not apply
#' this adjustment; recode after loading if needed.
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

  class(dat) <- c("mp_shock", "data.frame")
  attr(dat, "series") <- series
  dat
}
