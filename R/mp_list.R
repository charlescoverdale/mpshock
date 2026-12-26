#' List available monetary policy shock series
#'
#' Returns a metadata table of every shock or stance series bundled in the
#' package.
#'
#' @return A data frame with one row per series and columns:
#' * `series`: identifier used with [mp_shock()].
#' * `author`: short author string, e.g. "Nakamura and Steinsson (2018)".
#' * `country`: `"US"`, `"UK"` or `"AU"`.
#' * `frequency`: `"monthly"` or `"quarterly"`.
#' * `type`: `"shock"` for high-frequency monetary policy shocks and
#'   surprises, `"information"` for the central bank information shock,
#'   `"narrative"` for shocks measured against the central bank's own
#'   forecasts, `"shadow_rate"` for shadow-rate stance measures.
#' * `start`, `end`: coverage span as `Date`: the first and last month
#'   with a non-missing `shock`. Extra columns can reach further back (the
#'   `effr` column of [wu_xia] starts in 1960).
#' * `n`: number of non-missing shock observations in that span. It is
#'   smaller than the number of months where the source has no value for a
#'   meeting (see [mp_shock()]).
#' * `doi`: DOI of the source paper.
#' * `source_url`: canonical URL for the published series.
#' * `description`: short prose description.
#'
#' @examples
#' mp_list()
#'
#' @export
mp_list <- function() {
  meta <- .mp_meta_static()

  # Span the rows that carry a shock, so start, end and n describe the
  # same observations. Rows with only companion columns (wu_xia's effr
  # before the shadow rate begins) are not shock coverage.
  spans <- lapply(meta$series, function(s) {
    dat <- .mp_load_raw(s)
    dates <- dat$date[!is.na(dat$shock) & !is.na(dat$date)]
    list(
      start = min(dates),
      end   = max(dates),
      n     = length(dates)
    )
  })
  meta$start <- do.call("c", lapply(spans, `[[`, "start"))
  meta$end   <- do.call("c", lapply(spans, `[[`, "end"))
  meta$n     <- vapply(spans, `[[`, integer(1), "n")

  meta[, c("series", "author", "country", "frequency", "type",
           "start", "end", "n", "doi", "source_url", "description")]
}
