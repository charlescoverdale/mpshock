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
. Data: <https://sites.socsci.uci.edu/~swanson2/>.

## Details

See
[gss_target](https://charlescoverdale.github.io/mpshock/reference/gss_target.md)
for units, identification, rotation sensitivity, and aggregation
details; the same caveats apply to both factors since they come from a
joint rotation. September 2001 and May 2010 are `NA` here too.

**Regime coverage.** The path factor picks up forward-guidance
surprises. Over the bundled meetings its standard deviation is 1.03:
1.09 before 2009 and 0.85 from 2009 to 2015, when the policy rate was at
its lower bound.
