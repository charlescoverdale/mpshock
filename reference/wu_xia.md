# Wu-Xia shadow federal funds rate

The monthly Wu-Xia shadow federal funds rate from Wu and Xia (2016),
published by the Federal Reserve Bank of Atlanta. The shadow rate is the
short rate implied by the authors' term structure model. When the
federal funds rate is at its lower bound (2008-12 to 2015-12, and from
2020-03) the shadow rate can go below it, and is used to summarise the
stance of policy. The effective federal funds rate (`effr`) is included
for reference.

## Usage

``` r
wu_xia
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. First difference of shadow rate (percentage points per
  annum).

- shadow_rate:

  `numeric`. Wu-Xia shadow federal funds rate at last business day of
  the month (percentage points per annum).

- effr:

  `numeric`. Effective federal funds rate at last business day of the
  month (percentage points per annum).

- series:

  `character`. Series identifier `"wu_xia"`.

## Source

Wu, J. C., & Xia, F. D. (2016). "Measuring the Macroeconomic Impact of
Monetary Policy at the Zero Lower Bound." *Journal of Money, Credit and
Banking* 48(2-3): 253-291.
[doi:10.1111/jmcb.12300](https://doi.org/10.1111/jmcb.12300) . Data:
<https://www.atlantafed.org/research-and-data/data/wu-xia-shadow-federal-funds-rate>.
Copyright Federal Reserve Bank of Atlanta, which allows reproduction
with attribution, not for commercial gain:
<https://www.atlantafed.org/en/terms-of-use>.

## Details

**Stance vs shock.** The shadow rate is a **stance measure**, not a
policy shock. The `shock` column is the first difference of
`shadow_rate` and is provided for pipeline compatibility with other
series in the package. It conflates genuine policy news with Kalman-
filter revisions of the latent state. Users estimating shock IRFs should
prefer an event-study series
([nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md),
[bauer_swanson](https://charlescoverdale.github.io/mpshock/reference/bauer_swanson.md),
[miranda_agrippino_ricco](https://charlescoverdale.github.io/mpshock/reference/miranda_agrippino_ricco.md))
and reserve `wu_xia` for characterising the zero-lower-bound policy
stance.

**Model sensitivity.** Krippner (2020, *Journal of Money, Credit and
Banking* 52(4),
[doi:10.1111/jmcb.12613](https://doi.org/10.1111/jmcb.12613) ) shows
that estimates from the Wu-Xia model are sensitive to minor choices in
estimation. In the working paper version those are the lower bound and
whether 30-year rates are included. Check a result that relies on Wu-Xia
alone against another shadow-rate series.

**Vintage.** The series ends in February 2022. The Atlanta Fed suspended
updates in April 2022, for as long as the target range for the federal
funds rate is above 0 to 0.25 percent.
