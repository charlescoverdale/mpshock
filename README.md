
<!-- README.md is generated from README.Rmd. Please edit that file -->

# mpshock

<!-- badges: start -->

[![CRAN
status](https://www.r-pkg.org/badges/version/mpshock)](https://CRAN.R-project.org/package=mpshock)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/mpshock)](https://cran.r-project.org/package=mpshock)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/mpshock)](https://CRAN.R-project.org/package=mpshock)
[![Lifecycle:
stable](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
<!-- badges: end -->

A technical working paper for this package can be found
[here](https://charlescoverdale.github.io/files/coverdale_mpshock_2026.pdf).

Monetary policy shock and stance series for the United States, United
Kingdom, and Australia, bundled in R.

## What is a monetary policy shock?

When the Fed, the Bank of England, or the RBA announces a rate decision,
part of the move is expected by markets and part is not. The unexpected
part, once anything that merely reflects news about the economy is taken
out, is what economists call a **monetary policy shock**. It lets
empirical macroeconomists separate the effect of policy from policy’s
response to the economy, in an impulse response function (IRF), local
projection (LP), vector autoregression (VAR), or event study. A shadow
rate does a different job: it describes the stance of policy when the
policy rate itself is pinned at its floor.

Those series live as XLS and CSV files on authors’ own pages, central
bank sites, and GitHub, with different column names, date formats, and
update schedules. They also differ in method: the change in the intended
policy rate that the Fed’s own forecasts do not explain (Romer and Romer
2004), high-frequency identification around announcement windows
(Kuttner 2001; Gurkaynak, Sack, and Swanson 2005; Nakamura and Steinsson
2018), sign-restricted decompositions of joint rate-and-stock moves
(Jarocinski and Karadi 2020), and orthogonalisation against
pre-announcement public data or the Fed’s Greenbook forecasts (Bauer and
Swanson 2023; Miranda-Agrippino and Ricco 2021). The shadow rate comes
from a term structure model (Wu and Xia 2016). Each method gives a
different series, so it is worth checking a result with more than one.

`mpshock` centralises these series as tidy data frames with provenance,
loaded in one call, no network required.

## Who is this for?

`mpshock` is for empirical macroeconomists, central-bank research staff,
rates strategists, and PhD students. Typical uses are supplying the
identifying input to a local projection, VAR, proxy-SVAR, or event study
of asset-price responses to FOMC, MPC, or RBA announcements.

## Installation

``` r
install.packages("mpshock")

# Or install the development version from GitHub
# install.packages("devtools")
devtools::install_github("charlescoverdale/mpshock")
```

## Walkthrough

Every call into `mpshock` follows the same pattern: ask for a series by
name, then work with it as a tidy data frame. Here’s a guided tour
through the main functions. Lines that start with `#>` are the output.

### 1. See what’s available

``` r
# Attach the package
library(mpshock)

# mp_list() returns a metadata table with one row per bundled series
# (we select a subset of columns here for a readable display)
mp_list()[, c("series", "type", "start", "end", "n")]
#>                     series        type      start        end   n
#> 1       nakamura_steinsson       shock 2000-02-01 2014-03-01 159
#> 2            bauer_swanson       shock 1988-02-01 2023-12-01 431
#> 3               gss_target       shock 1991-07-01 2019-06-01 334
#> 4                 gss_path       shock 1991-07-01 2019-06-01 334
#> 5     jarocinski_karadi_mp       shock 1990-02-01 2026-09-01 440
#> 6    jarocinski_karadi_cbi information 1990-02-01 2026-09-01 440
#> 7  miranda_agrippino_ricco       shock 1991-01-01 2019-06-01 342
#> 8                   wu_xia shadow_rate 1990-02-01 2022-02-01 385
#> 9                    ukmpd       shock 1997-06-01 2026-09-01 346
#> 10         cesa_bianchi_uk       shock 1997-06-01 2015-01-01 212
#> 11       cloyne_hurtgen_uk   narrative 1997-06-01 2009-02-01 141
#> 12         hambur_haque_au       shock 2001-04-01 2019-12-01 217
#> 13              beckers_au   narrative 1994-01-01 2018-10-01 100
```

### 2. Load a series

``` r
# Load the Nakamura-Steinsson policy news shock into the object `ns`
ns <- mp_shock("nakamura_steinsson")

# head() shows the first six rows plus a provenance header
head(ns)
#> <mp_shock> nakamura_steinsson [monthly, 6 obs, 2000-02-01 to 2000-07-01]
#>        date      shock
#>  2000-02-01  0.0008308
#>  2000-03-01  0.0056992
#>  2000-04-01  0.0000000
#>  2000-05-01  0.0430389
#>  2000-06-01 -0.0126322
#>  2000-07-01  0.0000000
```

`ns` is an `mp_shock` object (inherits from `data.frame`). It has a
`date` column set to the first day of each month and a `shock` column in
percentage points. Months with no FOMC announcement are coded zero.
Months with an announcement that the source has no value for are `NA`:
in this series that is 11 months, because the authors leave out
unscheduled meetings and July 2008 to June 2009.

### 3. Check the citation

``` r
# mp_source() prints the paper, DOI, source URL, method, units and terms of use
mp_source("nakamura_steinsson")
#> nakamura_steinsson
#>   Nakamura and Steinsson (2018)
#>   DOI: 10.1093/qje/qjy004
#>   URL:
#>   https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/HZOXKN
#>   Policy news shock: first principal component of five interest-rate futures
#>   surprises in a 30-minute window around FOMC announcements, aggregated to
#>   monthly.
#>   Units: percentage points
#>   Terms: CC0 1.0 Universal
```

Always cite the underlying paper when you use a series in academic work.
See [Citation](#citation) for the full list.

### 4. Filter by date window

``` r
# Subset to the 2008 financial-crisis months using start and end arguments
crisis <- mp_shock("nakamura_steinsson",
                   start = "2008-01-01",
                   end   = "2008-06-30")
head(crisis)
#> <mp_shock> nakamura_steinsson [monthly, 6 obs, 2008-01-01 to 2008-06-01]
#>        date      shock
#>  2008-01-01 -0.0731878
#>  2008-02-01  0.0000000
#>  2008-03-01  0.0381265
#>  2008-04-01 -0.0500443
#>  2008-05-01  0.0000000
#>  2008-06-01 -0.0219068
```

January is the scheduled meeting of 30 January. The unscheduled cut of
22 January is not in the series.

### 5. Aggregate to quarterly

``` r
# Aggregate the monthly series to quarterly by summing within each quarter
ns_q <- mp_to_quarterly(ns, method = "sum")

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

A quarter is `NA` if one of its months is: here April 2001, when the
only announcement was an unscheduled cut. `method = "mean"` (arithmetic
mean within the quarter) and `method = "end"` (last month’s value) are
also supported. Interest rate levels, such as the Wu-Xia shadow rate,
are averaged over the quarter whatever the method.

### 6. Compute a running cumulative shock

``` r
# mp_cumulate() adds a `shock_cum` column with the running cumulative sum
ns_cum <- mp_cumulate(ns)
head(ns_cum)
#> <mp_shock> nakamura_steinsson [monthly, 6 obs, 2000-02-01 to 2000-07-01]
#>        date      shock shock_cum
#>  2000-02-01  0.0008308 0.0008308
#>  2000-03-01  0.0056992 0.0065300
#>  2000-04-01  0.0000000 0.0065300
#>  2000-05-01  0.0430389 0.0495689
#>  2000-06-01 -0.0126322 0.0369367
#>  2000-07-01  0.0000000 0.0369367
```

Pass `window = 12L` for a rolling 12-month sum instead. The cumulative
sum skips months that are `NA`; a rolling sum is `NA` if its window
contains one.

### 7. Multi-column series (Wu-Xia)

Not every bundled series has a single shock column. The Wu-Xia shadow
rate carries three data columns: the first-differenced `shock` for
pipeline compatibility, the level `shadow_rate`, and the effective
federal funds rate `effr` for reference.

``` r
# Load the Wu-Xia shadow rate for early 2014, near its lowest point
wx <- mp_shock("wu_xia", start = "2014-01-01", end = "2014-06-30")

head(wx)
#> <mp_shock> wu_xia [monthly, 6 obs, 2014-01-01 to 2014-06-01]
#>        date       shock shadow_rate effr
#>  2014-01-01 -0.24288825   -2.376123 0.07
#>  2014-02-01 -0.16616173   -2.542285 0.06
#>  2014-03-01 -0.08210188   -2.624387 0.06
#>  2014-04-01 -0.26739893   -2.891786 0.09
#>  2014-05-01 -0.09385686   -2.985643 0.08
#>  2014-06-01  0.09706115   -2.888582 0.09
```

## Example: comparing alternative shock series

A common robustness check: run the same regression with different
identification strategies and see whether the impulse responses line up.
Here’s how to line up two shock series on a common monthly grid.

``` r
# Load two alternative US monetary policy shocks over the same window
ns <- mp_shock("nakamura_steinsson", start = "2005-01-01", end = "2013-12-31")
bs <- mp_shock("bauer_swanson",      start = "2005-01-01", end = "2013-12-31")

# Merge by date; attach suffixes so the two shock columns can be told apart
panel <- merge(
  ns[, c("date", "shock")],       # NS shock series
  bs[, c("date", "shock")],       # BS orthogonalised surprise
  by = "date",
  suffixes = c("_ns", "_bs")
)

head(panel)
#>         date   shock_ns     shock_bs
#> 1 2005-01-01  0.0000000  0.000000000
#> 2 2005-02-01 -0.0062669 -0.028363463
#> 3 2005-03-01  0.0470540  0.059097594
#> 4 2005-04-01  0.0000000  0.000000000
#> 5 2005-05-01  0.0191051  0.007004621
#> 6 2005-06-01  0.0306630  0.044279413

# Pearson correlation of the two shock series over the common sample
cor(panel$shock_ns, panel$shock_bs, use = "pairwise.complete.obs")
#> [1] 0.8404293
```

From February 2000 to March 2014 the correlations between the four US
shock series (`nakamura_steinsson`, `bauer_swanson`,
`jarocinski_karadi_mp` and `miranda_agrippino_ricco`) run from 0.58 to
0.81. Brennan, Jacobson, Matthes, and Walker (2024, FEDS 2024-011) find
that estimates mostly agree across published shocks, though some
conclusions change with the data and method, so check results with a
second series.

## Series included

### United States

| Series | Author(s) | Type | Frequency | Span |
|----|----|----|----|----|
| `nakamura_steinsson` | Nakamura and Steinsson (2018) | Identified shock | Monthly | 2000-02 to 2014-03 |
| `bauer_swanson` | Bauer and Swanson (2023) | Orthogonalised surprise | Monthly | 1988-02 to 2023-12 |
| `gss_target` | Swanson (2021), GSS (2005) | Target factor | Monthly | 1991-07 to 2019-06 |
| `gss_path` | Swanson (2021), GSS (2005) | Forward-guidance factor | Monthly | 1991-07 to 2019-06 |
| `jarocinski_karadi_mp` | Jarocinski and Karadi (2020) | Pure MP shock | Monthly | 1990-02 to 2026-09 |
| `jarocinski_karadi_cbi` | Jarocinski and Karadi (2020) | CB information shock | Monthly | 1990-02 to 2026-09 |
| `miranda_agrippino_ricco` | Miranda-Agrippino and Ricco (2021) | Info-robust MP shock | Monthly | 1991-01 to 2019-06 |
| `wu_xia` | Wu and Xia (2016) | Shadow rate (stance) | Monthly | 1990-02 to 2022-02 |

### United Kingdom

| Series | Author(s) | Type | Frequency | Span |
|----|----|----|----|----|
| `ukmpd` | Braun, Miranda-Agrippino, Saha (2025) | Three-factor surprise (Target / Path / QE) | Monthly | 1997-06 to 2026-09 |
| `cesa_bianchi_uk` | Cesa-Bianchi, Thwaites, Vicondoa (2020) | High-frequency surprise | Monthly | 1997-06 to 2015-01 |
| `cloyne_hurtgen_uk` | Cloyne and Hurtgen (2016) | Narrative shock | Monthly | 1997-06 to 2009-02 |

### Australia

| Series | Author(s) | Type | Frequency | Span |
|----|----|----|----|----|
| `hambur_haque_au` | Hambur and Haque (2024) | Three-component surprise (action / path / term premium) | Monthly | 2001-04 to 2019-12 |
| `beckers_au` | Beckers (2020) | Narrative shock (Bishop-Tulip + credit spreads) | Quarterly | 1994-Q1 to 2018-Q4 |

The span is that of the `shock` column. The Wu-Xia series ends in
February 2022 because the Atlanta Fed has suspended updates while the
federal funds rate is off its lower bound; its `shadow_rate` column
starts in January 1990 and its `effr` column in 1960. The Bank of
England still updates the UKMPD, and Marek Jarocinski the
Jarocinski-Karadi shocks.

## Methodology notes

Users should be aware of a few caveats. Each per-series help file
(`?nakamura_steinsson`, `?bauer_swanson`, etc.) discusses these in more
depth.

- **Shock versus surprise.** “Surprise” refers to the raw market
  reaction to an announcement (e.g. NS first principal component, raw
  Bauer-Swanson MPS); “shock” refers to the exogenous structural
  component after removing predictable public information
  (e.g. MPS_ORTH, Miranda-Agrippino-Ricco residual, Jarocinski-Karadi
  MP). `mpshock` uses `shock` as a column name for pipeline uniformity;
  consult each series’ docs for what the underlying object is.
- **Information-effect debate.** The Nakamura-Steinsson (2018) “Fed
  information effect” interpretation is challenged by Bauer and Swanson
  (2023, AER), who argue that the Fed and forecasters respond to the
  same public news. MPS_ORTH (`bauer_swanson`) removes what public data
  predict; the informationally-robust shock (`miranda_agrippino_ricco`)
  removes what the Fed’s own forecasts predict.
- **Monthly aggregation.** The event-study series add up the surprises
  of each calendar month. The exception is `cesa_bianchi_uk`, whose
  authors spread each surprise over two months by the day of the
  meeting, following Gertler and Karadi (2015). Months with no
  announcement are coded zero, and months with an announcement that the
  source has no value for are `NA`. To leave the zeros out of an
  estimation, recode them as `NA` after loading.
- **Units.** Most series are in percentage points. `gss_target` and
  `gss_path` are in standard deviations, as Swanson publishes them.
  `attr(x, "units")` gives the units of any series. `hambur_haque_au` is
  converted from the authors’ component scores to percentage points; its
  help page gives the factors.
- **Wu-Xia sensitivity.** Estimates from the Wu-Xia model are sensitive
  to minor choices in estimation (Krippner 2020, JMCB), so check any
  result that relies on the level of the shadow rate against another
  series.

## Planned for future versions

- Euro-area shocks: Jarocinski-Karadi ECB version, Altavilla et
  al. (2019) Euro-Area Monetary Policy Database.
- Romer and Romer (2004) US narrative shocks.
- Bolhuis, Das, and Yao (2024 IMF WP) cross-country panel of 29 central
  banks’ HFI shocks.
- A vignette reproducing a Gertler-Karadi (2015) style impulse response
  using `mpshock` plus `lpirfs`.
- Brennan, Jacobson, Matthes, and Walker (2024) cross-series comparison
  helper.

## Terms of use of the data

The package’s MIT licence covers its code. The series belong to their
authors and publishers, on their own terms:

| Series | Terms |
|:---|:---|
| `nakamura_steinsson` | CC0 1.0 Universal |
| `bauer_swanson` | Federal Reserve Bank of San Francisco; non-commercial reproduction with credit |
| `gss_target` | No licence stated by the author; cite Swanson (2021) |
| `gss_path` | No licence stated by the author; cite Swanson (2021) |
| `jarocinski_karadi_mp` | CC BY 4.0; cite Jarocinski and Karadi (2020) |
| `jarocinski_karadi_cbi` | CC BY 4.0; cite Jarocinski and Karadi (2020) |
| `miranda_agrippino_ricco` | No licence stated by the authors; cite Miranda-Agrippino and Ricco (2021) and Degasperi and Ricco (2021) |
| `wu_xia` | Copyright Federal Reserve Bank of Atlanta; non-commercial reproduction with attribution |
| `ukmpd` | Copyright Bank of England, built on LSEG data; re-use beyond personal or internal non-commercial use needs the Bank’s permission |
| `cesa_bianchi_uk` | No licence stated by the authors; cite Cesa-Bianchi, Thwaites and Vicondoa (2020) |
| `cloyne_hurtgen_uk` | No licence stated by the authors; cite Cloyne and Hurtgen (2016) and Cesa-Bianchi, Thwaites and Vicondoa (2020) |
| `hambur_haque_au` | CC BY 4.0 (RBA) |
| `beckers_au` | CC BY 4.0 (RBA) |

## Functions

| Function            | Purpose                                               |
|---------------------|-------------------------------------------------------|
| `mp_shock()`        | Load a named series as a tidy data frame              |
| `mp_list()`         | Metadata table of available series                    |
| `mp_source()`       | Citation, source, units and terms of use for a series |
| `mp_align()`        | Align a series to a target data frame by date         |
| `mp_to_quarterly()` | Aggregate monthly series to quarterly                 |
| `mp_cumulate()`     | Cumulative or rolling-window shock sums               |

## Citation

Cite both the package and the underlying paper(s) for the series you
use. Package citation:

``` r
citation("mpshock")
#> To cite `mpshock` in academic work, cite both the package and the
#> underlying paper(s) for the series you used:
#> 
#>   Coverdale C (2026). _mpshock: Monetary Policy Shock Series for
#>   Empirical Macroeconomics_. R package version 0.1.2.9000,
#>   <https://github.com/charlescoverdale/mpshock>.
#> 
#> For the `nakamura_steinsson` series, additionally cite:
#> 
#>   Nakamura E, Steinsson J (2018). "High-Frequency Identification of
#>   Monetary Non-Neutrality: The Information Effect." _Quarterly Journal
#>   of Economics_, *133*(3), 1283-1330. doi:10.1093/qje/qjy004
#>   <https://doi.org/10.1093/qje/qjy004>.
#> 
#> For the `bauer_swanson` series, additionally cite:
#> 
#>   Bauer M, Swanson E (2023). "A Reassessment of Monetary Policy
#>   Surprises and High-Frequency Identification." _NBER Macroeconomics
#>   Annual_, *37*, 87-155. doi:10.1086/723574
#>   <https://doi.org/10.1086/723574>.
#> 
#> For the `gss_target` and `gss_path` series, additionally cite:
#> 
#>   Swanson E (2021). "Measuring the Effects of Federal Reserve Forward
#>   Guidance and Asset Purchases on Financial Markets." _Journal of
#>   Monetary Economics_, *118*, 32-53. doi:10.1016/j.jmoneco.2020.09.003
#>   <https://doi.org/10.1016/j.jmoneco.2020.09.003>.
#> 
#> For the `jarocinski_karadi_mp` and `jarocinski_karadi_cbi` series,
#> additionally cite:
#> 
#>   Jarocinski M, Karadi P (2020). "Deconstructing Monetary Policy
#>   Surprises: The Role of Information Shocks." _American Economic
#>   Journal: Macroeconomics_, *12*(2), 1-43. doi:10.1257/mac.20180090
#>   <https://doi.org/10.1257/mac.20180090>.
#> 
#> For the `miranda_agrippino_ricco` series, additionally cite:
#> 
#>   Miranda-Agrippino S, Ricco G (2021). "The Transmission of Monetary
#>   Policy Shocks." _American Economic Journal: Macroeconomics_, *13*(3),
#>   74-107. doi:10.1257/mac.20180124
#>   <https://doi.org/10.1257/mac.20180124>.
#> 
#> For the `wu_xia` series, additionally cite:
#> 
#>   Wu J, Xia F (2016). "Measuring the Macroeconomic Impact of Monetary
#>   Policy at the Zero Lower Bound." _Journal of Money, Credit and
#>   Banking_, *48*(2-3), 253-291. doi:10.1111/jmcb.12300
#>   <https://doi.org/10.1111/jmcb.12300>.
#> 
#> For the `ukmpd` series, additionally cite:
#> 
#>   Braun R, Miranda-Agrippino S, Saha T (2025). "Measuring Monetary
#>   Policy in the UK: The UK Monetary Policy Event-Study Database."
#>   _Journal of Monetary Economics_, *149*, 103645.
#>   doi:10.1016/j.jmoneco.2024.103645
#>   <https://doi.org/10.1016/j.jmoneco.2024.103645>.
#> 
#> For the `cesa_bianchi_uk` series, additionally cite:
#> 
#>   Cesa-Bianchi A, Thwaites G, Vicondoa A (2020). "Monetary policy
#>   transmission in the United Kingdom: A high frequency identification
#>   approach." _European Economic Review_, *123*, 103375.
#>   doi:10.1016/j.euroecorev.2020.103375
#>   <https://doi.org/10.1016/j.euroecorev.2020.103375>.
#> 
#> For the `cloyne_hurtgen_uk` series, additionally cite:
#> 
#>   Cloyne J, Hurtgen P (2016). "The Macroeconomic Effects of Monetary
#>   Policy: A New Measure for the United Kingdom." _American Economic
#>   Journal: Macroeconomics_, *8*(4), 75-102. doi:10.1257/mac.20150093
#>   <https://doi.org/10.1257/mac.20150093>.
#> 
#> For the `hambur_haque_au` series, additionally cite:
#> 
#>   Hambur J, Haque Q (2024). "Can we Use High-Frequency Data to Better
#>   Understand the Effects of Monetary Policy and its Communication? Yes
#>   and No!" _Economic Record_, *100*(328), 3-43.
#>   doi:10.1111/1475-4932.12786
#>   <https://doi.org/10.1111/1475-4932.12786>, Reserve Bank of Australia
#>   Research Discussion Paper 2023-04.
#> 
#> For the `beckers_au` series, additionally cite:
#> 
#>   Beckers B (2020). "Credit Spreads, Monetary Policy and the Price
#>   Puzzle in Australia." Technical Report RDP 2020-01, Reserve Bank of
#>   Australia. <https://www.rba.gov.au/publications/rdp/2020/2020-01/>.
#> 
#> To see these entries in BibTeX format, use 'print(<citation>,
#> bibtex=TRUE)', 'toBibtex(.)', or set
#> 'options(citation.bibtex.max=999)'.
```

Series citations:

| Series | Reference | DOI |
|----|----|----|
| `nakamura_steinsson` | Nakamura and Steinsson (2018). *Quarterly Journal of Economics* 133(3): 1283-1330. | [10.1093/qje/qjy004](https://doi.org/10.1093/qje/qjy004) |
| `bauer_swanson` | Bauer and Swanson (2023). *NBER Macroeconomics Annual* 37: 87-155. | [10.1086/723574](https://doi.org/10.1086/723574) |
| `gss_target`, `gss_path` | Swanson (2021). *Journal of Monetary Economics* 118: 32-53. | [10.1016/j.jmoneco.2020.09.003](https://doi.org/10.1016/j.jmoneco.2020.09.003) |
| `jarocinski_karadi_mp`, `jarocinski_karadi_cbi` | Jarocinski and Karadi (2020). *AEJ: Macroeconomics* 12(2): 1-43. | [10.1257/mac.20180090](https://doi.org/10.1257/mac.20180090) |
| `miranda_agrippino_ricco` | Miranda-Agrippino and Ricco (2021). *AEJ: Macroeconomics* 13(3): 74-107. | [10.1257/mac.20180124](https://doi.org/10.1257/mac.20180124) |
| `wu_xia` | Wu and Xia (2016). *Journal of Money, Credit and Banking* 48(2-3): 253-291. | [10.1111/jmcb.12300](https://doi.org/10.1111/jmcb.12300) |
| `ukmpd` | Braun, Miranda-Agrippino, and Saha (2025). *Journal of Monetary Economics* 149: 103645. | [10.1016/j.jmoneco.2024.103645](https://doi.org/10.1016/j.jmoneco.2024.103645) |
| `cesa_bianchi_uk` | Cesa-Bianchi, Thwaites, and Vicondoa (2020). *European Economic Review* 123: 103375. | [10.1016/j.euroecorev.2020.103375](https://doi.org/10.1016/j.euroecorev.2020.103375) |
| `cloyne_hurtgen_uk` | Cloyne and Hurtgen (2016). *AEJ: Macroeconomics* 8(4): 75-102. | [10.1257/mac.20150093](https://doi.org/10.1257/mac.20150093) |
| `hambur_haque_au` | Hambur and Haque (2024). *Economic Record* 100(328): 3-43. First issued as RBA Research Discussion Paper 2023-04. | [10.1111/1475-4932.12786](https://doi.org/10.1111/1475-4932.12786) |
| `beckers_au` | Beckers (2020). RBA Research Discussion Paper 2020-01. | [link](https://www.rba.gov.au/publications/rdp/2020/2020-01/) |

Original two-factor GSS: Gurkaynak, Sack, and Swanson (2005),
*International Journal of Central Banking* 1(1): 55-93.

## Related packages

| Package | Description |
|----|----|
| [`fred`](https://github.com/charlescoverdale/fred) | Federal Reserve Economic Data (US macro inputs for IRFs and LPs) |
| [`boe`](https://github.com/charlescoverdale/boe) | Bank of England data (UK rates and financial conditions) |
| [`readecb`](https://github.com/charlescoverdale/readecb) | European Central Bank data (Euro-area IRF panels) |
| [`yieldcurves`](https://github.com/charlescoverdale/yieldcurves) | Nelson-Siegel and Svensson yield curves |
| [`inflationkit`](https://github.com/charlescoverdale/inflationkit) | CPI decomposition, persistence, Phillips curve |
| [`nowcast`](https://github.com/charlescoverdale/nowcast) | Economic nowcasting with bridge equations |
| [`ivcheck`](https://github.com/charlescoverdale/ivcheck) | IV diagnostics for shock identification |

## Issues and requests

Report bugs or request additional series at [GitHub
Issues](https://github.com/charlescoverdale/mpshock/issues). Pull
requests for new series are welcome; please include a licensing check in
the PR description.

## Keywords

monetary policy, impulse response, local projection, high-frequency
identification, FOMC, shocks, shadow rate, empirical macroeconomics.
