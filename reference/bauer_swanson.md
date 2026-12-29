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
Treasury yield curve over the same window, log change in the Bloomberg
Commodity Spot Price index over the same window, and the option-implied
skewness of the 10-year Treasury yield. Bauer and Swanson (2023) define
each one next to their equation 14. The monthly file, which is the one
bundled here, measures the slope in another way than the paper: as the
10-year less the 3-month Treasury yield, not as the second principal
component of 1-to-10-year zero-coupon yields.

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

**March to December 2020.** The notes in the source workbook say that
MPS_ORTH is not calculated for these months, because the regression that
produces it leaves them out, and recommend dropping them or using the
raw MPS (`mps_raw`) instead. The workbook's monthly sheet has values
there all the same, and `shock` carries them unchanged: March 2020 is
-0.378, the largest in the series. The months are in the regression too.
Run on all 300 months with an announcement, it gives the authors'
monthly column exactly; without March to December 2020, the other months
would move by up to 0.04.

**September 2001.** Zero, as in the authors' monthly sheet, but not for
want of an announcement. They leave out the one of 17 September 2001,
made before markets opened for the first time since the attacks of 11
September.

**Vintage.** The authors' update of 11 October 2024, which runs to
December 2023 and was still the current one in December 2026.

**Terms.** The San Francisco Fed allows reproduction that is credited to
it and not for private gain; see <https://www.frbsf.org/site-policies>.
