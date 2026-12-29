# Jarocinski-Karadi pure monetary policy shock

The "pure" monetary policy shock from Jarocinski and Karadi (2020),
identified via sign restrictions on the joint response of short-term
interest rates and stock prices around FOMC announcements. The median
decomposition allows the MP and information shocks to co-occur. Monthly
US series from the authors' maintained update.

## Usage

``` r
jarocinski_karadi_mp
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. Pure MP shock (MP_median), percentage points.

- series:

  `character`. Series identifier `"jarocinski_karadi_mp"`.

## Source

Jarocinski, M., & Karadi, P. (2020). "Deconstructing Monetary Policy
Surprises: The Role of Information Shocks." *American Economic Journal:
Macroeconomics* 12(2): 1-43.
[doi:10.1257/mac.20180090](https://doi.org/10.1257/mac.20180090) .
Updated data: <https://github.com/marekjarocinski/jkshocks_update_fed>.

## Details

**Identification.** Two high-frequency surprises enter, both in
30-minute windows around FOMC announcements: an interest rate surprise
and the S&P 500. In the maintained update the interest rate surprise is
the first principal component of five futures surprises at horizons from
one month to one year (MP1, FF4 and ED2 to ED4). A 2-shock SVAR is
identified by sign restrictions: a positive MP shock raises rates and
lowers stocks (negative co-movement); a positive CB-information shock
raises both (positive co-movement).

**Median vs poor-man's decomposition.** The "poor-man's" variant sorts
events by sign pattern and assigns each surprise wholly to one shock.
The median variant solves the set-identified problem and picks the
rotation whose impulse responses lie at the median of admissible
rotations; both shocks can co-occur at every event. `mpshock` uses the
median version (`MP_median`, `CBI_median`). Results are set-identified,
not point-identified: users should report robustness across rotations.

**Licence.** The repository puts the data under a Creative Commons
Attribution 4.0 International licence.

**Dropped announcements.** The update leaves out an announcement with no
S&P 500 reading. In January 2008, October 2008, May 2010 and March 2020
the two shocks therefore do not add up to the month's interest rate
surprise. The zeros in September 2001 and May 2010 are announcements
left out, not months without one.

**An announcement that other series do not count.** The file includes
the Federal Reserve's press release of 25 November 2008 on buying
mortgage-backed securities, which did not come from an FOMC meeting.
[bauer_swanson](https://charlescoverdale.github.io/mpshock/reference/bauer_swanson.md),
[nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md)
and
[gss_target](https://charlescoverdale.github.io/mpshock/reference/gss_target.md)
have zero in that month. The release alone is -0.146, out of -0.352 for
September 2008 to June 2009, so allow for it when you compare the series
over the financial crisis.

**Critiques.** Acosta (2021, "The Perceived Causes of Monetary Policy
Surprises", working paper) notes that stock returns and interest rate
surprises are negatively correlated at high frequency, which leaves a
limited role for stock prices in telling the two shocks apart. Using
newspaper text instead, the paper finds information shocks about as
important as monetary shocks. Bauer and Swanson (2023,
[doi:10.1257/aer.20201220](https://doi.org/10.1257/aer.20201220) ) argue
instead that what looks like an information effect is the Fed and
private forecasters responding to the same public news.
