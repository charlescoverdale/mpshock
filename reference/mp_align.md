# Align a shock series to a target data frame by date

Left-joins a shock series onto a target data frame by the month of its
date column, so a panel dated at the end of the month lines up as well
as one dated at the start. Target rows with no match receive `NA` in the
shock column. Use this to line a shock series up with a macro panel
before running impulse responses or local projections.

## Usage

``` r
mp_align(shock, target, by = "date", fill_zero = FALSE)
```

## Arguments

- shock:

  An `mp_shock` object from
  [`mp_shock()`](https://charlescoverdale.github.io/mpshock/reference/mp_shock.md).

- target:

  A data frame containing a date column.

- by:

  Character(1). The name of the date column in `target`: a `Date`, a
  date-time, or text in YYYY-MM-DD format. Defaults to `"date"`.

- fill_zero:

  Logical(1). If `TRUE`, target rows that fall inside the span of the
  series but have no observation get `0` in the shock columns instead of
  `NA`. This happens when you join a quarterly series to a monthly
  panel, or have dropped months from the series. Defaults to `FALSE`.
  See Details for what is never filled.

## Value

`target`, with its rows and their order unchanged, plus a `shock` column
and any other numeric columns of the series under their own names. If
`target` already has a column of that name, the new one is prefixed with
the series name, for example `gss_target_shock`.

## Details

**Matching.** Every target row in a month gets that month's value.
[beckers_au](https://charlescoverdale.github.io/mpshock/reference/beckers_au.md)
and the output of
[`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
are dated by the first month of the quarter, so date a quarterly panel
the same way. If no target row matches, the function warns.

**Quarterly and yearly data.** A monthly shock joined to rows that are
three or twelve months apart gives each row the value of its own month,
and leaves the months in between out. That is rarely what you want, so
the function warns. Bring the shock to quarters first with
[`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md),
which adds shocks up and averages interest rates such as the shadow rate
in
[wu_xia](https://charlescoverdale.github.io/mpshock/reference/wu_xia.md).
For years, do the same by hand.

**What `fill_zero` leaves as `NA`.** Rows outside the span of the
series; months the series itself records as `NA`, because the source has
no value for that meeting (see
[`mp_shock()`](https://charlescoverdale.github.io/mpshock/reference/mp_shock.md));
columns that are not shocks (`shadow_rate` and `effr` in
[wu_xia](https://charlescoverdale.github.io/mpshock/reference/wu_xia.md),
`rate_chg` in
[beckers_au](https://charlescoverdale.github.io/mpshock/reference/beckers_au.md)
and the running totals from
[`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md));
and every column already in `target`.

## Examples

``` r
panel <- data.frame(
  date = seq(as.Date("2010-01-01"), as.Date("2010-06-01"), by = "month"),
  gdp_growth = rnorm(6)
)
aligned <- mp_align(mp_shock("nakamura_steinsson"), panel)
head(aligned)
#>         date   gdp_growth      shock
#> 1 2010-01-01 -1.400043517  0.0212716
#> 2 2010-02-01  0.255317055  0.0000000
#> 3 2010-03-01 -2.437263611 -0.0183998
#> 4 2010-04-01 -0.005571287  0.0004841
#> 5 2010-05-01  0.621552721         NA
#> 6 2010-06-01  1.148411606  0.0093090

# A second series does not overwrite the first
mp_align(mp_shock("bauer_swanson"), aligned)
#>         date   gdp_growth      shock bauer_swanson_shock      mps_raw
#> 1 2010-01-01 -1.400043517  0.0212716         0.063885560  0.038055695
#> 2 2010-02-01  0.255317055  0.0000000         0.000000000  0.000000000
#> 3 2010-03-01 -2.437263611 -0.0183998        -0.013509229 -0.030617731
#> 4 2010-04-01 -0.005571287  0.0004841        -0.001781526  0.001095254
#> 5 2010-05-01  0.621552721         NA         0.000000000  0.000000000
#> 6 2010-06-01  1.148411606  0.0093090         0.028184493  0.015590952
```
