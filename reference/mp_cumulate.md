# Cumulate a shock series

Computes running sums of a shock series. With `window = NULL`, returns
the full cumulative sum. With a finite `window`, returns a rolling
window sum of the last `window` observations.

## Usage

``` r
mp_cumulate(shock, window = NULL)
```

## Arguments

- shock:

  An `mp_shock` object from
  [`mp_shock()`](https://charlescoverdale.github.io/mpshock/reference/mp_shock.md).

- window:

  Integer, the rolling window length in observations. If `NULL`
  (default), computes the full cumulative sum.

## Value

A data frame with the same rows as `shock` and a new column `shock_cum`
(full cumulative) or `shock_roll` (rolling window). Other columns are
preserved.

## Details

**Order.** The sums follow the dates, whatever the order of the rows.

**NA handling.** `NA` in a shock marks a meeting with no value at source
(see
[`mp_shock()`](https://charlescoverdale.github.io/mpshock/reference/mp_shock.md)).
The full cumulative sum is `NA` in that month and then carries on from
the shocks that were observed, so later values leave the missing meeting
out. A rolling sum is `NA` whenever any month in its window is `NA`. The
first `window - 1` rolling sums cover only the observations available so
far.

## Examples

``` r
cum <- mp_cumulate(mp_shock("nakamura_steinsson"))
head(cum)
#> <mp_shock> nakamura_steinsson [monthly, 6 obs, 2000-02-01 to 2000-07-01]
#>        date      shock shock_cum
#>  2000-02-01  0.0008308 0.0008308
#>  2000-03-01  0.0056992 0.0065300
#>  2000-04-01  0.0000000 0.0065300
#>  2000-05-01  0.0430389 0.0495689
#>  2000-06-01 -0.0126322 0.0369367
#>  2000-07-01  0.0000000 0.0369367

roll <- mp_cumulate(mp_shock("nakamura_steinsson"), window = 12)
head(roll, 15)
#> <mp_shock> nakamura_steinsson [monthly, 15 obs, 2000-02-01 to 2001-04-01]
#>        date      shock shock_roll
#>  2000-02-01  0.0008308  0.0008308
#>  2000-03-01  0.0056992  0.0065300
#>  2000-04-01  0.0000000  0.0065300
#>  2000-05-01  0.0430389  0.0495689
#>  2000-06-01 -0.0126322  0.0369367
#>  2000-07-01  0.0000000  0.0369367
#>  2000-08-01  0.0149640  0.0519007
#>  2000-09-01  0.0000000  0.0519007
#>  2000-10-01  0.0286143  0.0805150
#>  2000-11-01  0.0078881  0.0884031
#> ... 5 more rows. Call `mp_source("nakamura_steinsson")` for citation.
```
