# Nakamura-Steinsson policy news shock

The monthly policy news shock series from Nakamura and Steinsson (2018).
Each monthly observation is the sum of high-frequency FOMC-event
surprises occurring within the month. The surprise at each FOMC
announcement is the first principal component of changes in five
interest-rate futures (Fed Funds and Eurodollar) in a 30-minute window
bracketing the announcement. Months with no FOMC announcement are coded
as zero; months with an announcement the authors leave out are `NA`.

## Usage

``` r
nakamura_steinsson
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. Policy news shock, scaled to one-year Treasury-yield
  equivalents (percentage points).

- series:

  `character`. Series identifier `"nakamura_steinsson"`.

## Source

Nakamura, E., & Steinsson, J. (2018). "High-Frequency Identification of
Monetary Non-Neutrality: The Information Effect." *Quarterly Journal of
Economics* 133(3): 1283-1330.
[doi:10.1093/qje/qjy004](https://doi.org/10.1093/qje/qjy004) .
Replication archive on Harvard Dataverse:
<https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/HZOXKN>
(CC0 1.0 Universal public domain dedication).

## Details

**Scaling.** The scale of a principal component is arbitrary. The
authors set it so that a shock of 1 raises the one-year nominal Treasury
yield by one percentage point. Magnitudes are therefore not directly
comparable to surprises in a single futures contract.

**Interpretation caveat.** NS frame their policy-news shock as evidence
of a "Fed information effect": hawkish surprises raise private-sector
growth forecasts. Bauer and Swanson (2023, *American Economic Review*
113(3), [doi:10.1257/aer.20201220](https://doi.org/10.1257/aer.20201220)
) argue the pattern is better explained by the Fed and professional
forecasters reacting to the same pre-meeting public data ("Fed response
to news"). Users estimating causal macro effects of policy should
consider
[bauer_swanson](https://charlescoverdale.github.io/mpshock/reference/bauer_swanson.md)
(MPS_ORTH) or
[miranda_agrippino_ricco](https://charlescoverdale.github.io/mpshock/reference/miranda_agrippino_ricco.md)
as alternatives that address this bias.

**Meetings left out.** This is the authors' baseline sample of 106
scheduled meetings. It leaves out every unscheduled meeting and the peak
of the financial crisis, July 2008 to June 2009. The shock is `NA` in
the 11 months whose announcements are all left out: April 2001,
September 2001, August, September, October and December 2008, January,
March, April and June 2009, and May 2010.

**Months that hold only part of the news.** Four months had a scheduled
meeting and an unscheduled announcement as well, and hold the value for
the scheduled one alone. January 2001 matters most: it reads as almost
no surprise, in the month of the unscheduled half-point cut of 3
January. The authors' file `PolicyNewsShocksWeb.xlsx`, on Jon
Steinsson's page at Berkeley
(<https://eml.berkeley.edu/~jsteinsson/papers/PolicyNewsShocksWeb.xlsx>),
has a second series from 1995 with most of the announcements left out
here:

|              |        |                                  |                  |
|--------------|--------|----------------------------------|------------------|
| Month        | Here   | Second series, all announcements | Left out here    |
| January 2001 | 0.002  | -0.134                           | 3 January        |
| August 2007  | -0.007 | 0.025                            | 10 and 17 August |
| January 2008 | -0.073 | -0.084                           | 22 January       |
| March 2008   | 0.038  | 0.050                            | 11 March         |
