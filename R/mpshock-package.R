#' mpshock: Monetary Policy Shock Series for Empirical Macroeconomics
#'
#' Provides a curated collection of monetary policy shock and stance series
#' from the empirical macroeconomics literature, bundled as tidy data
#' frames with provenance metadata. All data is bundled; no runtime
#' network access is required.
#'
#' @section Main functions:
#'
#' * [mp_shock()] loads a named series.
#' * [mp_list()] returns a metadata table of available series.
#' * [mp_source()] returns the citation and source URL for a series.
#' * [mp_align()] aligns a series to a target data frame by date.
#' * [mp_to_quarterly()] aggregates monthly series to quarterly.
#' * [mp_cumulate()] computes cumulative or rolling-window shock sums.
#'
#' @section Bundled series:
#'
#' United States:
#' * [nakamura_steinsson]: policy news shock, 2000-02 to 2014-03.
#' * [bauer_swanson]: orthogonalised MP surprise, 1988-02 to 2023-12.
#' * [gss_target]: GSS target factor (Swanson extended), 1991-07 to 2019-06.
#' * [gss_path]: GSS path factor (Swanson extended), 1991-07 to 2019-06.
#' * [jarocinski_karadi_mp]: pure MP shock, 1990-02 to 2026-09.
#' * [jarocinski_karadi_cbi]: CB information shock, 1990-02 to 2026-09.
#' * [miranda_agrippino_ricco]: informationally-robust MP shock, 1991-01 to 2019-06.
#' * [wu_xia]: shadow federal funds rate, 1990-01 to 2022-02 (shock from
#'   1990-02); the effective federal funds rate runs from 1960-01.
#'
#' United Kingdom:
#' * [ukmpd]: three-factor UK event-study database (Target / Path / QE),
#'   1997-06 to 2026-09.
#' * [cesa_bianchi_uk]: UK high-frequency surprise, 1997-06 to 2015-01.
#' * [cloyne_hurtgen_uk]: UK narrative shock, 1997-06 to 2009-02.
#'
#' Australia:
#' * [hambur_haque_au]: three-component RBA HFI shock (action / path /
#'   term premium), 2001-04 to 2019-12.
#' * [beckers_au]: RBA narrative shock (Bishop-Tulip + credit spreads),
#'   quarterly 1994-Q1 to 2018-Q4.
#'
#' @section Further reading:
#'
#' For general background on shock identification, see Ramey (2016),
#' "Macroeconomic Shocks and Their Propagation," *Handbook of
#' Macroeconomics* 2: 71-162, \doi{10.1016/bs.hesmac.2016.03.003}. For why
#' published US series based on market prices differ, and when that matters, see
#' Brennan, Jacobson, Matthes, and Walker (2024), "Monetary Policy Shocks: Data
#' or Methods?" *Finance and Economics Discussion Series* 2024-011,
#' \doi{10.17016/FEDS.2024.011}.
#'
#' @keywords internal
"_PACKAGE"

# cli's cli_abort(), cli_warn() and cli_inform() call rlang, which cli only suggests
#' @importFrom cli cli_abort cli_inform cli_warn
#' @importFrom rlang abort
#' @importFrom stats aggregate
#' @importFrom utils data
NULL
