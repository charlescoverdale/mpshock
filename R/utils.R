`%||%` <- function(a, b) if (is.null(a)) b else a

# Static metadata table. Single source of truth for available series names
# and their published attribution. Spans and observation counts are computed
# on demand by mp_list() by loading the actual bundled datasets.
.mp_meta_static <- function() {
  data.frame(
    series = c(
      # US
      "nakamura_steinsson",
      "bauer_swanson",
      "gss_target",
      "gss_path",
      "jarocinski_karadi_mp",
      "jarocinski_karadi_cbi",
      "miranda_agrippino_ricco",
      "wu_xia",
      # UK
      "ukmpd",
      "cesa_bianchi_uk",
      "cloyne_hurtgen_uk",
      # AU
      "hambur_haque_au",
      "beckers_au"
    ),
    author = c(
      "Nakamura and Steinsson (2018)",
      "Bauer and Swanson (2023)",
      "Gurkaynak, Sack, Swanson (2005) / Swanson (2021)",
      "Gurkaynak, Sack, Swanson (2005) / Swanson (2021)",
      "Jarocinski and Karadi (2020)",
      "Jarocinski and Karadi (2020)",
      "Miranda-Agrippino and Ricco (2021)",
      "Wu and Xia (2016)",
      "Braun, Miranda-Agrippino, Saha (2025)",
      "Cesa-Bianchi, Thwaites, Vicondoa (2020)",
      "Cloyne and Hurtgen (2016)",
      "Hambur and Haque (2024)",
      "Beckers (2020)"
    ),
    country = c(
      "US", "US", "US", "US", "US", "US", "US", "US",
      "UK", "UK", "UK",
      "AU", "AU"
    ),
    frequency = c(
      rep("monthly", 12L),
      "quarterly"
    ),
    type = c(
      "shock", "shock", "shock", "shock",
      "shock", "information", "shock", "shadow_rate",
      "shock", "shock", "narrative",
      "shock", "narrative"
    ),
    doi = c(
      "10.1093/qje/qjy004",
      "10.1086/723574",
      "10.1016/j.jmoneco.2020.09.003",
      "10.1016/j.jmoneco.2020.09.003",
      "10.1257/mac.20180090",
      "10.1257/mac.20180090",
      "10.1257/mac.20180124",
      "10.1111/jmcb.12300",
      "10.1016/j.jmoneco.2024.103645",
      "10.1016/j.euroecorev.2020.103375",
      "10.1257/mac.20150093",
      "10.1111/1475-4932.12786",
      "10.47688/rdp2020-01"
    ),
    source_url = c(
      "https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/HZOXKN",
      "https://www.frbsf.org/research-and-insights/data-and-indicators/monetary-policy-surprises/",
      "https://sites.socsci.uci.edu/~swanson2/researchpublished.html",
      "https://sites.socsci.uci.edu/~swanson2/researchpublished.html",
      "https://github.com/marekjarocinski/jkshocks_update_fed",
      "https://github.com/marekjarocinski/jkshocks_update_fed",
      "https://github.com/riccardo-degasperi/info-policy-surprises",
      "https://www.atlantafed.org/research-and-data/data/wu-xia-shadow-federal-funds-rate",
      "https://www.bankofengland.co.uk/working-paper/2023/measuring-monetary-policy-in-the-uk-ukmpd",
      "https://ambrogiocesabianchi.com/publications.html",
      "https://ambrogiocesabianchi.com/publications.html",
      "https://www.rba.gov.au/publications/rdp/2023/2023-04/",
      "https://www.rba.gov.au/publications/rdp/2020/2020-01/"
    ),
    description = c(
      "Policy news shock: first principal component of five interest-rate futures surprises in a 30-minute window around FOMC announcements, aggregated to monthly.",
      "Orthogonalised monetary policy surprise (MPS_ORTH): high-frequency FOMC-event surprise purged of predictability from public information.",
      "Federal Funds Rate factor (extended): the Swanson (2021) three-factor decomposition analogue of the original GSS target factor, aggregated to monthly.",
      "Forward Guidance factor (extended): the Swanson (2021) three-factor decomposition analogue of the original GSS path factor, aggregated to monthly.",
      "Pure monetary policy shock (median decomposition): high-frequency FOMC surprise identified by sign restrictions on the joint rate-stock response.",
      "Central bank information shock (median decomposition): the component of FOMC surprises co-moving rates and stocks in the same direction.",
      "Informationally-robust monetary policy shock: FF4 high-frequency surprise orthogonalised against the Fed's Greenbook information set.",
      "Shadow federal funds rate: the short rate implied by the Wu-Xia term structure model, which can go below the lower bound. Shock column is the first difference.",
      "UK Monetary Policy Event-Study Database (UKMPD): three-factor decomposition (Target, Path, QE) of high-frequency surprises around Bank of England MPC announcements. Updated by the Bank of England.",
      "UK high-frequency monetary policy surprise: change in three-month sterling futures in a 30-minute window around MPC decisions and Inflation Reports, spread over two months by day of the month.",
      "UK narrative monetary policy shock: changes in Bank Rate that forecasts of output growth and inflation do not explain, in the style of Romer and Romer. Extension by Cesa-Bianchi, Thwaites and Vicondoa.",
      "Australian monetary policy surprise: three-component decomposition (action, path, term premium) of OIS and AGS yield moves around RBA cash-rate decisions.",
      "Australian narrative monetary policy shock: cash-rate changes that the RBA's forecasts and credit spreads do not explain (Beckers's 'BT-CS' series), quarterly."
    ),
    stringsAsFactors = FALSE
  )
}

# Load a bundled dataset by name, bypassing validation. Used internally by
# mp_list() and mp_shock(). Returns the raw data frame as saved in data/.
.mp_load_raw <- function(series) {
  env <- new.env(parent = emptyenv())
  utils::data(list = series, package = "mpshock", envir = env)
  if (!exists(series, envir = env, inherits = FALSE)) {
    cli::cli_abort("Failed to load series {.val {series}} from package data.")
  }
  env[[series]]
}

# Attributes that say what a series is and where it came from
.mp_provenance <- c("series", "frequency", "units", "source_doi", "source_url",
                    "license", "downloaded", "note")

copy_provenance <- function(to, from) {
  for (a in .mp_provenance) attr(to, a) <- attr(from, a, exact = TRUE)
  to
}

# The series column is the authority: rbind() keeps the attributes of its first
# argument, whatever the others hold
series_name <- function(x) {
  names <- unique(x[["series"]])
  if (length(names) > 0L) names else attr(x, "series") %||% "(unknown)"
}

# Two series stacked with rbind() must not be added together
check_one_series <- function(shock, call = parent.frame()) {
  if (!inherits(shock$date, "Date") || anyNA(shock$date)) {
    cli::cli_abort("{.arg shock} must have a {.field date} column of dates.",
                   call = call)
  }
  if (anyDuplicated(format(shock$date, "%Y-%m"))) {
    cli::cli_abort(c(
      "{.arg shock} must have one row per month.",
      "i" = "Handle stacked series one at a time."
    ), call = call)
  }
}

# Columns that hold a level (an interest rate or a running total), which
# cannot be added up over a quarter or set to zero where there is no data.
.mp_level_cols <- c("shadow_rate", "effr", "shock_cum", "shock_roll")

validate_date <- function(x, arg = "date") {
  if (inherits(x, "Date")) return(invisible(x))
  # Read a date-time as the day it shows, not the day it falls on in UTC
  if (inherits(x, "POSIXt")) x <- format(x, "%Y-%m-%d")
  x <- if (is.factor(x)) as.character(x) else x
  # as.Date() reads "01/02/2008" as the year 1 and a number as days since 1970
  year_first <- is.character(x) && all(grepl("^[0-9]{4}[-/]", x))
  parsed <- if (year_first) {
    tryCatch(as.Date(x), error = function(e) NULL, warning = function(w) NULL)
  }
  if (is.null(parsed) || anyNA(parsed)) {
    cli::cli_abort("{.arg {arg}} must be a Date or a character vector in YYYY-MM-DD format.")
  }
  parsed
}

# A start or end filter: one date, not missing
validate_bound <- function(x, arg) {
  if (length(x) != 1L || is.na(x)) {
    cli::cli_abort("{.arg {arg}} must be a single date.")
  }
  validate_date(x, arg)
}

validate_series <- function(series) {
  choices <- .mp_meta_static()$series
  if (length(series) != 1L || !is.character(series)) {
    cli::cli_abort("{.arg series} must be a single character string.")
  }
  if (!series %in% choices) {
    cli::cli_abort(c(
      "Unknown series {.val {series}}.",
      "i" = "Available series: {.val {choices}}."
    ))
  }
  invisible(series)
}
