# Aggregate a monthly shock series to quarterly frequency

Converts a monthly `mp_shock` object to quarterly observations using one
of three aggregation methods.

## Usage

``` r
mp_to_quarterly(shock, method = c("sum", "mean", "end"))
```

## Arguments

- shock:

  An `mp_shock` object from
  [`mp_shock()`](https://charlescoverdale.github.io/mpshock/reference/mp_shock.md)
  at monthly frequency.

- method:

  Character(1). How to aggregate the shock columns. One of `"sum"` (the
  default, usual choice for additive shocks), `"mean"` (arithmetic mean
  of months in the quarter), or `"end"` (last month's value). Interest
  rate levels are averaged whatever the method.

## Value

A data frame with one row per quarter, containing a `date` column set to
the first day of the quarter, the aggregated `shock` column, and the
series identifier. If the months come from two series joined end to end,
each quarter has the name of its own months, and both names if it has
months of both. Class `c("mp_shock", "data.frame")`, with the attributes
of `shock` and `frequency = "quarterly"`.

## Details

**Method selection.** For identified shocks
([nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md),
[bauer_swanson](https://charlescoverdale.github.io/mpshock/reference/bauer_swanson.md),
[jarocinski_karadi_mp](https://charlescoverdale.github.io/mpshock/reference/jarocinski_karadi_mp.md),
[miranda_agrippino_ricco](https://charlescoverdale.github.io/mpshock/reference/miranda_agrippino_ricco.md)),
`"sum"` is the standard choice because the underlying objects are
additive surprises at FOMC events. `"mean"` is appropriate when the
dependent variable is itself a quarterly-average interest rate.

**Levels.** `method` applies to shocks. Columns that hold a level, which
are `shadow_rate` and `effr` in
[wu_xia](https://charlescoverdale.github.io/mpshock/reference/wu_xia.md)
and the running totals from
[`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md),
are averaged over the quarter whatever the method, because a sum of
three interest rates is not an interest rate. For the end-of-quarter
shadow rate, keep the March, June, September and December rows of the
monthly series.

**NA handling.** A quarter is `NA` if any of its months is `NA` (under
`"end"`, if its last month is). `NA` in a shock marks a meeting with no
value at source (see
[`mp_shock()`](https://charlescoverdale.github.io/mpshock/reference/mp_shock.md)),
so the quarter's total is not known: the
[nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md)
shock is `NA` from 2008 Q3 to 2009 Q2, for example. To add up the
observed months instead, set the missing months to zero first. Months
before the start or after the end of the series are not counted as
missing, so the first and last quarters may cover fewer than three
months. Nor are months whose rows you have dropped, so do not remove the
`NA` rows before calling this function.

## Examples

``` r
ns_q <- mp_to_quarterly(mp_shock("nakamura_steinsson"), method = "sum")
head(ns_q)
#> <mp_shock> nakamura_steinsson [quarterly, 6 obs, 2000-01-01 to 2001-04-01]
#>        date      shock
#>  2000-01-01  0.0065300
#>  2000-04-01  0.0304067
#>  2000-07-01  0.0149640
#>  2000-10-01  0.0646717
#>  2001-01-01 -0.0684769
#>  2001-04-01         NA
```
