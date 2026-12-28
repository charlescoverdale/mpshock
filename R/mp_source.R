#' Citation and provenance for a shock series
#'
#' Returns a single-row data frame with the author, DOI, source URL, units,
#' terms of use, and short description for the named series. Also prints them
#' to the console.
#'
#' @param series Character(1). Name of the series. See [mp_list()] for
#'   available series.
#'
#' @return Invisibly, a one-row data frame with columns `series`, `author`,
#'   `doi`, `source_url`, `description`, `units` and `license`. `doi` is empty
#'   for [beckers_au], whose DOI is \doi{10.47688/rdp2020-01}.
#'
#' @examples
#' mp_source("nakamura_steinsson")
#'
#' @export
mp_source <- function(series) {
  validate_series(series)
  meta <- .mp_meta_static()
  row <- meta[meta$series == series, c("series", "author", "doi",
                                       "source_url", "description"),
              drop = FALSE]
  row.names(row) <- NULL
  dat <- .mp_load_raw(series)
  row$units <- attr(dat, "units")
  row$license <- attr(dat, "license")

  cli::cli_inform(c(
    "{.strong {row$series}}",
    " " = "{row$author}",
    if (nzchar(row$doi)) c(" " = "DOI: {row$doi}"),
    " " = "URL: {row$source_url}",
    " " = "{row$description}",
    " " = "Units: {row$units}",
    " " = "Terms: {row$license}"
  ))

  invisible(row)
}
