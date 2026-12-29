# UK Monetary Policy Event-Study Database (Braun-Miranda-Agrippino-Saha)

The UK equivalent of the Swanson (2021) three-factor decomposition: a
principal-component rotation of high-frequency surprises in
short-sterling futures and gilt yields around Bank of England MPC
announcements. Bundled at monthly frequency; months with no MPC
announcement are coded zero, and months whose only announcement is
missing from the database are `NA`.

## Usage

``` r
ukmpd
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. Target factor, percentage points on the first three-month
  futures contract.

- path:

  `numeric`. Path factor, percentage points on the fourth three-month
  futures contract.

- qe:

  `numeric`. QE factor, percentage points on the 10-year gilt yield.

- series:

  `character`. Series identifier `"ukmpd"`.

## Source

Braun, R., Miranda-Agrippino, S., & Saha, T. (2025). "Measuring Monetary
Policy in the UK: The UK Monetary Policy Event-Study Database." *Journal
of Monetary Economics* 149.
[doi:10.1016/j.jmoneco.2024.103645](https://doi.org/10.1016/j.jmoneco.2024.103645)
. Data:
<https://www.bankofengland.co.uk/working-paper/2023/measuring-monetary-policy-in-the-uk-ukmpd>.

## Details

**Three factors.** The UK Monetary Policy Event-Study Database (UKMPD)
takes three principal components of the surprises in the first four
three-month sterling futures (SONIA futures since 2021) and the 2-, 5-
and 10-year gilt yields. It rotates them into Target (Bank Rate), Path
(forward guidance) and QE (asset purchases), on Swanson's (2021)
restrictions. The package bundles `shock = Target`, with `path` and `qe`
as additional columns. The database also has surprises in OIS rates,
share prices and exchange rates; they do not enter the factors and are
not bundled.

**Units.** A positive value is a tightening. The factors are scaled so
that a Target of 1 moves the first futures contract by one percentage
point; a Path of 1 does the same to the fourth contract, about a year
ahead, and a QE of 1 to the 10-year gilt yield. (A regression of the
database's own surprises on the three factors gives 1.00, 1.02 and
1.00.) The first contract is a three-month rate, so Target covers a
slightly longer horizon than its US counterpart.

**Press conferences.** The database also covers press conferences for
the Inflation Report and Monetary Policy Report. The package leaves
those rows out and sums MPC announcements only.

**Missing meetings.** The Bank's file has no data for seven MPC
announcements, because of gaps in the market data or a 7am publication
time. July 1998, March 2001, April 2003, and May, August and November
2020 are therefore `NA`. The seventh, the cut of 11 March 2020, is
missing from March 2020, which holds the sum of that month's other two
announcements.

**Vintage.** The Bank's revision of September 2026. The page linked
below has any later one.

**Earlier years.** All three UK series here start in June 1997. The
original Cloyne and Hurtgen (2016) data start in 1975.

**Terms.** The workbook states no licence of its own. The Bank's general
terms allow personal use and internal, non-commercial use within an
organisation, and ask you to request permission for anything else; see
<https://www.bankofengland.co.uk/legal>. The underlying prices are from
LSEG, and the Bank sends anybody who wants to re-use those to LSEG.

If you publish work that rests on this series, take your own copy from
the Bank's page below.
