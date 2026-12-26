# Bauer-Swanson orthogonalised monetary policy surprise

The monthly orthogonalised monetary policy surprise series (MPS_ORTH)
from Bauer and Swanson (2023), with the raw MPS alongside. The
orthogonalised series removes predictability from public economic
information available before each FOMC meeting, isolating a genuinely
exogenous monetary-policy innovation.

## Usage

``` r
bauer_swanson
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. Orthogonalised MPS, percentage points.

- mps_raw:

  `numeric`. Raw high-frequency MPS summed within the month, percentage
  points.

- series:

  `character`. Series identifier `"bauer_swanson"`.

## Source

Bauer, M. D., & Swanson, E. T. (2023). "A Reassessment of Monetary
Policy Surprises and High-Frequency Identification." *NBER
Macroeconomics Annual* 37: 87-155.
[doi:10.1086/723574](https://doi.org/10.1086/723574) . Data:
<https://www.frbsf.org/research-and-insights/data-and-indicators/monetary-policy-surprises/>.

## Details

**Orthogonalisation.** MPS_ORTH is the OLS residual from regressing the
raw MPS on six pre-announcement predictors: surprise in the most recent
nonfarm payrolls release, trailing 12-month employment growth, log S&P
500 change over the prior three months, change in the slope of the
Treasury yield curve over the same window (the second principal
component of 1-to-10-year zero-coupon yields), log change in the
Bloomberg Commodity Spot Price index over the same window, and the
option-implied skewness of the 10-year Treasury yield, averaged over the
month before. Bauer and Swanson (2023) define each one next to their
equation 14.

**Relation to
[nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md).**
Both series use a first principal component of tight-window futures
surprises. MPS_ORTH additionally removes predictability from public
data, which Bauer- Swanson argue isolates the policy shock from the "Fed
response to news" that NS attribute to a Fed information effect.

**What stays in.** The six predictors are public data. Anything the
announcement reveals that they do not predict, including any private
information of the Fed's, stays in MPS_ORTH. Hoesch, Rossi, and
Sekhposyan (2023,
[doi:10.1257/mac.20200068](https://doi.org/10.1257/mac.20200068) ) find
that this information channel was important historically and is much
weaker in recent years.

**March to December 2020.** The notes in the source workbook recommend
leaving these months out, or using the raw MPS (`mps_raw`) for them,
because the regression that produces MPS_ORTH excludes them. The
workbook's monthly sheet still has MPS_ORTH values there, and `shock`
carries them unchanged.

**Vintage.** Bundled from the FRBSF-maintained update covering through
December 2023. For a frozen vintage, download directly from the source
URL in
[`mp_source()`](https://charlescoverdale.github.io/mpshock/reference/mp_source.md).
