# GSS path factor (Swanson extended)

The Forward Guidance factor from Swanson's (2021) three-factor
decomposition of high-frequency FOMC surprises, the direct extension of
the original "path" factor in Gurkaynak, Sack, and Swanson (2005).
Event-level factor values are summed within calendar months; months with
no FOMC announcement are coded as zero.

## Usage

``` r
gss_path
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. GSS path factor, standard deviations.

- series:

  `character`. Series identifier `"gss_path"`.

## Source

Swanson, E. T. (2021). "Measuring the Effects of Federal Reserve Forward
Guidance and Asset Purchases on Financial Markets." *Journal of Monetary
Economics* 118: 32-53.
[doi:10.1016/j.jmoneco.2020.09.003](https://doi.org/10.1016/j.jmoneco.2020.09.003)
. Data: <https://sites.socsci.uci.edu/~swanson2/researchpublished.html>.

## Details

See
[gss_target](https://charlescoverdale.github.io/mpshock/reference/gss_target.md)
for units, identification, rotation sensitivity, and aggregation
details; the same caveats apply to both factors since they come from a
joint rotation. September 2001 and May 2010 are `NA` here too.

**By period.** The standard deviation of the path factor over the 241
announcements is 1 by construction: 1.08 before 2009, 0.84 from 2009 to
October 2015, when the policy rate was at its lower bound, and 0.75
after that.
