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

**Do not read anything into where a line ends.** Seven of the series are
regression residuals or principal components, so their average is zero
by construction:
[nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md),
[bauer_swanson](https://charlescoverdale.github.io/mpshock/reference/bauer_swanson.md),
[gss_target](https://charlescoverdale.github.io/mpshock/reference/gss_target.md),
[gss_path](https://charlescoverdale.github.io/mpshock/reference/gss_path.md),
[miranda_agrippino_ricco](https://charlescoverdale.github.io/mpshock/reference/miranda_agrippino_ricco.md),
[hambur_haque_au](https://charlescoverdale.github.io/mpshock/reference/hambur_haque_au.md)
and
[beckers_au](https://charlescoverdale.github.io/mpshock/reference/beckers_au.md).
Added up over their whole span they come back to zero, whatever the
central bank did. The others,
[jarocinski_karadi_mp](https://charlescoverdale.github.io/mpshock/reference/jarocinski_karadi_mp.md),
[jarocinski_karadi_cbi](https://charlescoverdale.github.io/mpshock/reference/jarocinski_karadi_cbi.md),
[ukmpd](https://charlescoverdale.github.io/mpshock/reference/ukmpd.md),
[cesa_bianchi_uk](https://charlescoverdale.github.io/mpshock/reference/cesa_bianchi_uk.md),
[cloyne_hurtgen_uk](https://charlescoverdale.github.io/mpshock/reference/cloyne_hurtgen_uk.md)
and
[wu_xia](https://charlescoverdale.github.io/mpshock/reference/wu_xia.md),
do not. A gap between two lines at the end of a sample can therefore be
a matter of how the series were built. Compare when the lines rise and
fall. To put several series in one chart, first take each one's own
average over the dates in the chart out of it, as in the last example.
Every line then ends at zero.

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

# To compare series, take each one's own average out first
jk <- mp_shock("jarocinski_karadi_mp", start = "2000-02-01", end = "2014-03-31")
jk$shock <- jk$shock - mean(jk$shock, na.rm = TRUE)
tail(mp_cumulate(jk))
#> <mp_shock> jarocinski_karadi_mp [monthly, 6 obs, 2013-10-01 to 2014-03-01]
#>        date        shock     shock_cum
#>  2013-10-01  0.025626562 -3.613983e-02
#>  2013-11-01  0.006900472 -2.923936e-02
#>  2013-12-01 -0.037876938 -6.711630e-02
#>  2014-01-01  0.032723422 -3.439287e-02
#>  2014-02-01  0.006900472 -2.749240e-02
#>  2014-03-01  0.027492402 -7.979728e-17
```
