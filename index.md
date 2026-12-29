# mpshock

[![CRAN
status](https://www.r-pkg.org/badges/version/mpshock)](https://CRAN.R-project.org/package=mpshock)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/mpshock)](https://CRAN.R-project.org/package=mpshock)
[![Total
Downloads](https://cranlogs.r-pkg.org/badges/grand-total/mpshock)](https://CRAN.R-project.org/package=mpshock)
[![R-CMD-check](https://github.com/charlescoverdale/mpshock/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/charlescoverdale/mpshock/actions/workflows/R-CMD-check.yaml)
[![License:
MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

**mpshock** has ready-made measures of surprise interest rate moves in
the United States, the United Kingdom and Australia.

## When is a rate cut a rate rise?

On 4 December 2008 the Bank of England cut its interest rate from 3 per
cent to 2. Within half an hour, market interest rates had gone *up*.
Traders had expected an even bigger cut, so the cut itself was no news.
The news was that the Bank had stopped about 0.2 points short of what
they expected. For the economy, that was a small surprise rise.

Economists call that surprise a **monetary policy shock**, and it is the
part worth studying. Central banks raise rates when the economy is
running hot and cut them when it is sinking. So comparing the economy
after rises with the economy after cuts tells you as much about what
central banks react to as about what they cause. A surprise is closer to
an experiment: ideally, it has nothing to do with where the economy was
heading. Follow inflation or jobs after the surprises, and you can see
what interest rates themselves do.

Researchers have spent decades measuring these surprises, but each paper
has its own file, with its own dates, units and gaps. `mpshock` puts 13
of the best-known series in one format, with the paper to cite and the
terms of use of each. It works offline.

## How is this different from what already exists?

``` r

library(mpshock)
fed <- mp_shock("bauer_swanson")   # Federal Reserve surprises, month by month since 1988
```

|  | **mpshock** | [**hfdshocks**](https://github.com/martinbaumgaertner/hfdshocks) | [**USMPD**](https://www.frbsf.org/research-and-insights/data-and-indicators/us-monetary-policy-event-study-database/) | **Authors’ own files** |
|----|----|----|----|----|
| Covers | United States, United Kingdom, Australia | Euro area | United States | One paper each |
| What you get | Finished series, one value a month or quarter | Surprises it works out from the European Central Bank’s data | How some 30 prices moved around each Federal Reserve event, and surprises worked out from them | One finished series, in its own layout |
| What it is | R package | R package on GitHub | Spreadsheet with R code, from the San Francisco Fed | Spreadsheets and text files |

For the latest Federal Reserve meeting, or surprises by the day, use the
USMPD. For the euro area, use `hfdshocks`. Use `mpshock` when you want a
published series now, or want to know if your result survives a change
of series.

## Installation

``` r

# The version this page describes
# install.packages("devtools")
devtools::install_github("charlescoverdale/mpshock")

# The version on CRAN
install.packages("mpshock")
```

This page describes version 0.1.2.9000. The CRAN version, 0.1.2, has
errors in six of the series, so use the one on GitHub until the next
release. The [change
log](https://github.com/charlescoverdale/mpshock/blob/main/NEWS.md)
lists them.

## Examples

### 1. What did the markets not see coming?

``` r

library(mpshock)

uk <- mp_shock("ukmpd")
subset(uk, date >= "2008-10-01" & date <= "2009-03-01")
#>        date       shock        path           qe
#>  2008-10-01  0.08733651 -0.09609794  0.013389113
#>  2008-11-01 -0.42120344  0.03103072  0.070528887
#>  2008-12-01  0.21132949 -0.07356789  0.026064023
#>  2009-01-01  0.03557451  0.03801764 -0.021926516
#>  2009-02-01  0.02480092  0.02189427  0.005888026
#>  2009-03-01  0.04398930  0.08316221 -0.091028701
```

`shock` is the surprise in percentage points, and a positive value means
tighter than expected. In November 2008 the Bank cut by 1.5 points and
0.4 of that was a surprise. In December it cut by 1 point and the
surprise was the other way. The columns `path` and `qe` are surprises
about later rates and about bond buying.

``` r

par(mar = c(3, 4.5, 2.5, 1), las = 1, bty = "l")
plot(shock ~ date, uk, type = "h", lwd = 2, col = "#1f4e79", ylim = c(-0.5, 0.3), yaxs = "i",
     xlab = "", ylab = "Percentage points")
abline(h = 0, col = "grey60")
text(as.Date(c("2009-03-01", "2009-05-01", "2023-01-01")), c(-0.42, 0.22, 0.2),
     c("November 2008", "December 2008", "June 2023"), pos = c(4, 4, 2), col = "grey30")
title("Surprises in the Bank of England's interest rate", adj = 0, font.main = 1)
```

![Bar chart of surprises in the Bank of England's interest rate, month
by month from 1997 to 2026. The largest is a cut of 0.42 points in
November 2008. There are almost none from 2010 to
2015.](reference/figures/README-chart-1.png)

From 2010 to 2015 the Bank’s rate stayed at 0.5 per cent, and there was
little to be surprised by.

### 2. Which series should I use?

| If you want to know | Start with |
|----|----|
| What US interest rates do to the economy | `bauer_swanson`. It takes out what public data could have predicted, and runs to 2023 |
| The same, as a check | `miranda_agrippino_ricco`, which takes out what the Fed’s own forecasts explain, or `jarocinski_karadi_mp`, which uses share prices to tell policy from news about the economy |
| How the Fed’s news about the economy moves markets | `jarocinski_karadi_cbi` |
| Whether a rate move or a hint about later moves did it | `gss_target` for the move, `gss_path` for the hint |
| Whether you can match a paper that used it | `nakamura_steinsson` |
| How loose policy was when rates were stuck near zero | `wu_xia`. It is a level, not a surprise |
| What UK interest rates do | `ukmpd`. For a different method, use `cloyne_hurtgen_uk`, which compares each rate change with the forecasts of the time |
| What Australian interest rates do | `hambur_haque_au` by month, or `beckers_au` by quarter for a different method |

No series is the right one. Whichever you choose, run your work again
with a second.

### 3. Do the series agree?

[`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md)
adds the surprises up. Here are four series for the Federal Reserve,
which all set out to measure the same thing. Three of them are built to
average zero, so they come back to zero over their own span whatever the
Fed did. The fourth is not. To compare like with like, take each one’s
average out first:

``` r

names <- c("bauer_swanson", "miranda_agrippino_ricco", "nakamura_steinsson", "jarocinski_karadi_mp")
total <- lapply(names, function(s) {
  x <- mp_shock(s, start = "2000-02-01", end = "2014-03-31")
  x$shock <- x$shock - mean(x$shock, na.rm = TRUE)   # take out its own average
  mp_cumulate(x)
})

colours <- c("#1f4e79", "#7f7f7f", "#e0a030", "#c0504d")
par(mar = c(3, 4.5, 2.5, 1), las = 1, bty = "l")
plot(shock_cum ~ date, total[[1]], type = "n", ylim = c(-1.1, 0.4), yaxs = "i",
     xlab = "", ylab = "Percentage points")
for (i in 1:4) lines(shock_cum ~ date, total[[i]], col = colours[i], lwd = 2)
legend("bottomleft", c("Bauer and Swanson", "Miranda-Agrippino and Ricco", "Nakamura and Steinsson",
                       "Jarocinski and Karadi"), col = colours, lwd = 2, bty = "n")
title("Federal Reserve surprises less their average, added up", adj = 0, font.main = 1)
```

![Line chart of four US series, each less its own average, added up from
February 2000 to March 2014. All four fall in 2001. From late 2008 the
Jarocinski-Karadi line falls while the Bauer-Swanson and
Miranda-Agrippino-Ricco lines rise. All four end at zero, because their
averages have been taken out.](reference/figures/README-agree-1.png)

All the lines end at zero because of that step, so where a line ends
tells you nothing. What you can compare is when it rises and falls.

They agree about 2001, when the Fed cut faster than expected. They
disagree about the financial crisis: Jarocinski and Karadi say that
policy kept surprising on the loose side, and two of the others say the
opposite. About half of the Jarocinski and Karadi fall is a single press
release, of 25 November 2008 on buying mortgage bonds. It did not come
from a Fed policy meeting, and Bauer and Swanson leave it out. Nakamura
and Steinsson leave most of the crisis out, hence the gaps. Month by
month, the correlation between any two of the four is between 0.58 and
0.81 (0.47 to 0.81 on the 159 months that every US series covers, as in
the paper).

### 4. How do I join a series to my own data?

[`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
adds the months up to quarters, and
[`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md)
joins the result to your data by date. Your rows stay as they are:

``` r

gdp <- data.frame(date = as.Date(c("2008-07-01", "2008-10-01", "2009-01-01", "2009-04-01")),
                  gdp = c(1, 2, 3, 4))   # your figures go here

shocks <- mp_to_quarterly(mp_shock("ukmpd"))
mp_align(shocks, gdp)
#>         date gdp        shock         path           qe
#> 1 2008-07-01   1  0.003494109 -0.001244607  0.004389793
#> 2 2008-10-01   2 -0.122537441 -0.138635106  0.109982024
#> 3 2009-01-01   3  0.104364726  0.143074116 -0.107067191
#> 4 2009-04-01   4  0.003020229  0.071670531 -0.067598001
```

From there, estimate how the economy responds with a package such as
[lpirfs](https://CRAN.R-project.org/package=lpirfs),
[vars](https://CRAN.R-project.org/package=vars) or
[BVAR](https://CRAN.R-project.org/package=BVAR).

### 5. Whom do I cite, and may I use it?

``` r

mp_source("jarocinski_karadi_mp")
#> jarocinski_karadi_mp
#>   Jarocinski and Karadi (2020)
#>   DOI: 10.1257/mac.20180090
#>   URL: https://github.com/marekjarocinski/jkshocks_update_fed
#>   Pure monetary policy shock (median decomposition): high-frequency FOMC
#>   surprise identified by sign restrictions on the joint rate-stock response.
#>   Units: percentage points
#>   Terms: CC BY 4.0; cite Jarocinski and Karadi (2020)
```

Cite the paper behind each series you use, as well as the package. The
[last table on this page](#licence) has the terms of all of them.

## Functions

### Series

| Function | What it does |
|----|----|
| [`mp_shock()`](https://charlescoverdale.github.io/mpshock/reference/mp_shock.md) | Loads one series, for all dates or some |
| [`mp_list()`](https://charlescoverdale.github.io/mpshock/reference/mp_list.md) | Lists the series, with their dates and sources |
| [`mp_source()`](https://charlescoverdale.github.io/mpshock/reference/mp_source.md) | Gives the paper to cite, the units and the terms of use |

### Preparing a series

| Function | What it does |
|----|----|
| [`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md) | Turns months into quarters |
| [`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md) | Joins a series to your data by date |
| [`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md) | Adds surprises up, from the start or over a moving window |

### United States

| Series | Paper | What it measures | Dates |
|----|----|----|----|
| `bauer_swanson` | [Bauer and Swanson (2023)](https://doi.org/10.1086/723574) | Market surprise, less what public data predict | February 1988 to December 2023 |
| `miranda_agrippino_ricco` | [Miranda-Agrippino and Ricco (2021)](https://doi.org/10.1257/mac.20180124) | Market surprise, less what the Fed’s forecasts explain | January 1991 to June 2019 |
| `jarocinski_karadi_mp` | [Jarocinski and Karadi (2020)](https://doi.org/10.1257/mac.20180090) | The part of the surprise that moves shares the opposite way: policy | February 1990 to September 2026 |
| `jarocinski_karadi_cbi` | [Jarocinski and Karadi (2020)](https://doi.org/10.1257/mac.20180090) | The part that moves shares the same way: news about the economy | February 1990 to September 2026 |
| `nakamura_steinsson` | [Nakamura and Steinsson (2018)](https://doi.org/10.1093/qje/qjy004) | Market surprise over the next year of rates, at scheduled meetings | February 2000 to March 2014 |
| `gss_target` | [Swanson (2021)](https://doi.org/10.1016/j.jmoneco.2020.09.003) | Surprise in the current rate | July 1991 to June 2019 |
| `gss_path` | [Swanson (2021)](https://doi.org/10.1016/j.jmoneco.2020.09.003) | Surprise about later rates | July 1991 to June 2019 |
| `wu_xia` | [Wu and Xia (2016)](https://doi.org/10.1111/jmcb.12300) | Shadow interest rate, which can go below zero | February 1990 to February 2022 |

### United Kingdom

| Series | Paper | What it measures | Dates |
|----|----|----|----|
| `ukmpd` | [Braun, Miranda-Agrippino and Saha (2025)](https://doi.org/10.1016/j.jmoneco.2024.103645) | Surprises in the current rate, later rates and bond buying | June 1997 to September 2026 |
| `cesa_bianchi_uk` | [Cesa-Bianchi, Thwaites and Vicondoa (2020)](https://doi.org/10.1016/j.euroecorev.2020.103375) | Market surprise, spread over two months | June 1997 to January 2015 |
| `cloyne_hurtgen_uk` | [Cloyne and Hürtgen (2016)](https://doi.org/10.1257/mac.20150093) | Rate changes that forecasts do not explain | June 1997 to February 2009 |

### Australia

| Series | Paper | What it measures | Dates |
|----|----|----|----|
| `hambur_haque_au` | [Hambur and Haque (2024)](https://doi.org/10.1111/1475-4932.12786) | Surprises in the current rate, later rates and the term premium | April 2001 to December 2019 |
| `beckers_au` | [Beckers (2020)](https://doi.org/10.47688/rdp2020-01) | Rate changes that forecasts and credit spreads do not explain | 1994 Q1 to 2018 Q4 |

### Good to know

- **Zero and missing are different.** Zero means no announcement that
  month. `NA` means that there was one, but the authors have no value
  for it. In files that the authors publish by month, a few zeros are
  announcements they leave out: September 2001 in `bauer_swanson`, for
  example. In `cesa_bianchi_uk` every zero is a month with an
  announcement, so keep them.
- **`nakamura_steinsson` leaves out unscheduled meetings.** January 2001
  reads as almost no surprise, although the Fed cut by half a point on 3
  January, between scheduled meetings. The [help
  page](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.html)
  lists the months concerned.
- **Where a running total ends means little.** Seven series average zero
  by construction, so they add up to zero. The [help page of
  `mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.html)
  says which.
- **Units.** Percentage points, except `gss_target` and `gss_path`,
  which are in standard deviations. The interest rate behind each series
  differs too, so compare shapes and not sizes.
- **`wu_xia` is not a shock.** It is an estimated interest rate. Its
  `shock` column is only the change from month to month.
- **The pandemic.** The notes that come with `bauer_swanson` advise
  against using its values for March to December 2020.
- **How current it is.** The Bank of England and Marek Jarocinski still
  update their series, and new releases of the package follow. The
  others end where their authors’ files end.
- **The methods are disputed.** Economists disagree about how much of a
  surprise is news about the economy. The help pages give both sides.

A [working
paper](https://charlescoverdale.github.io/publications/mpshock/)
describes the series and compares them.

## Academic references

- Nakamura, E. and Steinsson, J. (2018). Identification in
  macroeconomics. *Journal of Economic Perspectives*, 32(3), 59-86.
  [doi:10.1257/jep.32.3.59](https://doi.org/10.1257/jep.32.3.59). The
  place to start: how anyone can tell what monetary policy does.
- Ramey, V. A. (2016). Macroeconomic shocks and their propagation.
  *Handbook of Macroeconomics*, 2, 71-162.
  [doi:10.1016/bs.hesmac.2016.03.003](https://doi.org/10.1016/bs.hesmac.2016.03.003).
  A survey of shocks of every kind, monetary ones included.
- Bauer, M. D. and Swanson, E. T. (2023). A reassessment of monetary
  policy surprises and high-frequency identification. *NBER
  Macroeconomics Annual*, 37, 87-155.
  [doi:10.1086/723574](https://doi.org/10.1086/723574). Why raw
  surprises need cleaning first.
- Brennan, C. M., Jacobson, M. M., Matthes, C. and Walker, T. B. (2024).
  Monetary policy shocks: data or methods? *Finance and Economics
  Discussion Series*, 2024-011.
  [doi:10.17016/FEDS.2024.011](https://doi.org/10.17016/FEDS.2024.011).
  How far published series differ, and when it matters.

## Related packages

| Package | What it does |
|----|----|
| [ivcheck](https://github.com/charlescoverdale/ivcheck) | Tests whether an instrument, such as a shock, is valid |
| [boe](https://github.com/charlescoverdale/boe) | Bank of England data: interest rates, yields and exchange rates |
| [fred](https://github.com/charlescoverdale/fred) | US economic data from the Federal Reserve Bank of St Louis |
| [readoecd](https://github.com/charlescoverdale/readoecd) | Economic data for OECD countries, Australia included |

## Licence

The code is under the MIT licence. **The series are not.** Each belongs
to its authors or publisher, on these terms, checked on 28 and 29
December 2026:

| Series | What you may do | Where it says so |
|----|----|----|
| `nakamura_steinsson` | Anything (CC0) | [Harvard Dataverse](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/HZOXKN) |
| `jarocinski_karadi_mp`, `jarocinski_karadi_cbi` | Anything, if you credit the authors (CC BY 4.0) | [The authors’ repository](https://github.com/marekjarocinski/jkshocks_update_fed) |
| `hambur_haque_au`, `beckers_au` | Anything, if you credit the authors and the Reserve Bank of Australia (CC BY 4.0, the terms of its website) | [Reserve Bank of Australia](https://www.rba.gov.au/copyright/) |
| `bauer_swanson` | Reproduce it with credit to the Federal Reserve Bank of San Francisco, but not for private gain | [Its site policies](https://www.frbsf.org/site-policies/) |
| `wu_xia` | Reproduce it with credit to the Federal Reserve Bank of Atlanta, but not for commercial gain | [Its terms of use](https://www.atlantafed.org/en/terms-of-use) |
| `ukmpd` | Use it yourself, or inside one organisation for something that is not commercial. Ask the Bank of England for anything else. The prices behind it belong to LSEG | [Bank of England](https://www.bankofengland.co.uk/legal) |
| `gss_target`, `gss_path` | No terms stated. Cite the paper | [Eric Swanson’s page](https://sites.socsci.uci.edu/~swanson2/researchpublished.html) |
| `miranda_agrippino_ricco` | No terms stated. Cite the paper, and Degasperi and Ricco (2021), who extended it | [The authors’ repository](https://github.com/riccardo-degasperi/info-policy-surprises) |
| `cesa_bianchi_uk`, `cloyne_hurtgen_uk` | No terms stated. Cite the papers | [Ambrogio Cesa-Bianchi’s page](https://ambrogiocesabianchi.com/publications.html) |

“No terms stated” does not mean that anything goes. If you want to
publish or sell the numbers themselves, ask the authors first.

Please report problems at [GitHub
Issues](https://github.com/charlescoverdale/mpshock/issues).

## Keywords

monetary policy shocks, monetary policy surprises, interest rates,
high-frequency identification, impulse response, local projections,
Federal Reserve, Bank of England, Reserve Bank of Australia, shadow
rate, macroeconomics, R package
