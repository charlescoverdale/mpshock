#' Print an mp_shock object
#'
#' Prints a short provenance header followed by the first rows of the
#' shock series.
#'
#' @param x An `mp_shock` object.
#' @param n Integer, number of rows to print. Default 10.
#' @param ... Ignored.
#'
#' @return `x`, invisibly.
#'
#' @examples
#' print(mp_shock("nakamura_steinsson"))
#'
#' @export
print.mp_shock <- function(x, n = 10L, ...) {
  series <- series_name(x)
  n_obs <- nrow(x)
  dates <- if (inherits(x$date, "Date")) x$date[!is.na(x$date)]
  date_range <- if (n_obs == 0L) {
    "empty"
  } else if (length(dates) > 0L) {
    paste(format(min(dates)), "to", format(max(dates)))
  }
  facts <- paste(c(attr(x, "frequency"), paste(n_obs, "obs"), date_range),
                 collapse = ", ")
  name <- if (length(series) > 1L) paste(length(series), "series") else series

  cli::cli_inform("{.strong <mp_shock>} {name} [{facts}]")

  df <- as.data.frame(x)
  if (length(series) == 1L) df$series <- NULL
  head_n <- min(n, n_obs)
  if (head_n > 0L) {
    print(utils::head(df, head_n), row.names = FALSE)
  }
  if (n_obs > head_n) {
    more <- "... {n_obs - head_n} more row{?s}."
    if (length(series) == 1L && series %in% mp_list()$series) {
      more <- paste(more, "Call {.code mp_source({.val {series}})} for citation.")
    }
    cli::cli_inform(more)
  }
  invisible(x)
}

#' @export
format.mp_shock <- function(x, ...) {
  sprintf("<mp_shock: %s, %d obs>", paste(series_name(x), collapse = " + "), nrow(x))
}

# rbind() would leave the first series' name, units, frequency and source on all the
# rows. A stack keeps only what is the same for every series in it.
#' @export
rbind.mp_shock <- function(..., deparse.level = 1, make.row.names = TRUE,
                           stringsAsFactors = FALSE, factor.exclude = TRUE) {
  out    <- rbind.data.frame(..., make.row.names = make.row.names,
                             stringsAsFactors = stringsAsFactors,
                             factor.exclude = factor.exclude)
  tables <- Filter(length, list(...))
  for (a in .mp_provenance) {
    if (length(unique(lapply(tables, attr, a, exact = TRUE))) > 1L) attr(out, a) <- NULL
  }
  out
}

# Base R drops the units, frequency and source when columns are selected
#' @export
`[.mp_shock` <- function(x, ...) {
  out <- NextMethod()
  if (is.data.frame(out)) copy_provenance(out, x) else out
}
