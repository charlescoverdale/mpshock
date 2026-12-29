# GSS target factor (Swanson extended)

The Federal Funds Rate factor from Swanson's (2021) three-factor
decomposition of high-frequency FOMC surprises, the direct extension of
the original "target" factor in Gurkaynak, Sack, and Swanson (2005).
Event-level factor values are summed within calendar months; months with
no FOMC announcement are coded as zero.

## Usage

``` r
gss_target
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. GSS target factor, standard deviations.

- series:

  `character`. Series identifier `"gss_target"`.

## Source

Swanson, E. T. (2021). "Measuring the Effects of Federal Reserve Forward
Guidance and Asset Purchases on Financial Markets." *Journal of Monetary
Economics* 118: 32-53.
[doi:10.1016/j.jmoneco.2020.09.003](https://doi.org/10.1016/j.jmoneco.2020.09.003)
. Data: <https://sites.socsci.uci.edu/~swanson2/researchpublished.html>.
Original two-factor decomposition: Gurkaynak, R. S., Sack, B., and
Swanson, E. T. (2005), *International Journal of Central Banking* 1(1):
55-93.

## Details

**Units.** Swanson scales the factors to standard deviations, not
percentage points. A value of 1 is one standard deviation of the target
factor over the meetings from July 1991 to December 2008. The path
factor is scaled over the whole sample instead, July 1991 to June 2019.

**Identification.** Swanson (2021) takes the first three principal
components of the changes in federal funds futures, Eurodollar futures
and Treasury yields in a 30-minute window around each FOMC announcement.
The paper then rotates them so that (i) forward guidance and (ii) asset
purchases have no effect on the current federal funds rate, and (iii)
the asset purchase factor is as small as possible before the policy rate
reached zero, from 1991 to 2008. All three factors come from one
estimation over the whole sample, so new meetings cannot simply be added
to the end of the series.

**Relation to GSS 2005.** Gurkaynak, Sack, and Swanson (2005) have two
factors, target and path. The third, for large-scale asset purchases, is
Swanson's addition. It is not bundled here; the workbook has it.

**Monthly aggregation.** Event-level factors are summed within calendar
months. Months with no FOMC announcement are coded 0. September 2001 and
May 2010 are `NA`: the FOMC met and issued a statement, but Swanson's
file has no row for it. To tell "no meeting" from "a meeting with no
surprise", recode the months without a meeting as `NA` before
estimation.
