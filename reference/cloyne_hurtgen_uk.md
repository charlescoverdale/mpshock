# Cloyne-Hurtgen UK narrative monetary policy shock

Narrative Romer-Romer-style monetary policy shock for the United
Kingdom. Changes in Bank Rate are purged of their systematic response to
forecasts, leaving the part that policymakers' information does not
explain. Monthly frequency.

## Usage

``` r
cloyne_hurtgen_uk
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. UK narrative shock, percentage points.

- series:

  `character`. Series identifier `"cloyne_hurtgen_uk"`.

## Source

Cloyne, J., & Hurtgen, P. (2016). "The Macroeconomic Effects of Monetary
Policy: A New Measure for the United Kingdom." *American Economic
Journal: Macroeconomics* 8(4): 75-102.
[doi:10.1257/mac.20150093](https://doi.org/10.1257/mac.20150093) . Data:
workbook of Cesa-Bianchi, Thwaites, and Vicondoa (2020,
[doi:10.1016/j.euroecorev.2020.103375](https://doi.org/10.1016/j.euroecorev.2020.103375)
), <https://sites.google.com/site/ambropo/publications>.

## Details

**Narrative identification.** Cloyne and Hurtgen (2016) regress the
change in Bank Rate at each policy decision on what policymakers knew at
the time: forecasts of output growth and inflation for the current
quarter and the two ahead, the revisions to them, the previous quarter's
data, unemployment in the three months before, and the level of interest
rates two weeks before. The forecasts are the Bank of England's
*Inflation Report* projections from 1993 and those of the National
Institute of Economic and Social Research before that. The residual is
the shock. (This follows the working paper, Bank of England Staff
Working Paper 493.)

**Which version.** The original paper covers 1975 to 2007. The series
here is the column headed "Extension of Cloyne and Hurtgen (2016)" in
the workbook of Cesa-Bianchi, Thwaites, and Vicondoa (2020), which
starts in June 1997 and runs to February 2009. For the original data,
see openICPSR project 114114.
