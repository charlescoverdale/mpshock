# Beckers Australian narrative monetary policy shock

Narrative Romer-Romer-style monetary policy shock for Australia. RBA
cash-rate changes are purged of their systematic response to the Bank's
forecasts, as in Bishop and Tulip (2017), and to credit spreads.
Quarterly frequency. `shock` is Beckers's credit-spread-augmented series
("BT-CS"); the Bishop-Tulip series without credit spreads (`bt`) is
included alongside for comparison.

## Usage

``` r
beckers_au
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation quarter.

- shock:

  `numeric`. BT-CS shock, percentage points.

- bt:

  `numeric`. Bishop-Tulip shock, without credit spreads, percentage
  points.

- rate_chg:

  `numeric`. Cash-rate change at that one meeting, percentage points. It
  is not the change over the quarter: 2008 Q4 is -0.75, while the cash
  rate fell by 2.75 over the quarter.

- series:

  `character`. Series identifier `"beckers_au"`.

## Source

Beckers, B. (2020). "Credit Spreads, Monetary Policy and the Price
Puzzle." Reserve Bank of Australia Research Discussion Paper 2020-01.
[doi:10.47688/rdp2020-01](https://doi.org/10.47688/rdp2020-01) .
<https://www.rba.gov.au/publications/rdp/2020/2020-01/>. CC BY 4.0.
Bishop-Tulip methodology: Bishop, J., & Tulip, P. (2017). "Anticipatory
Monetary Policy and the Price Puzzle." RBA Research Discussion Paper
2017-02.

## Details

**Construction.** `bt` is the residual from a regression of the change
in the cash rate on its level the month before, the RBA's forecasts of
underlying inflation and GDP growth two quarters ahead, its estimate of
the current unemployment rate, and the revisions to the inflation and
GDP forecasts. `shock` adds three credit spreads at the end of the month
before: 3-month bank bills over overnight indexed swaps, the large
business lending rate over bank bills, and US BBB corporate bonds over
10-year Treasuries. Estimating both from the paper's data file gives
these two columns exactly.

**Frequency.** This is the only quarterly series in the package, so it
does not need
[`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md).

**One meeting per quarter.** Beckers measures the shock and the rate
change at one Board meeting in each quarter: March, June, September and
December to 1999, then February, May, August and November. Changes at
the quarter's other meetings are not in the series.

**By month.** `date` is the first month of the quarter, one or two
months before that meeting. In a monthly panel the shock would come
before the decision, so move `date` to the month of the meeting first.
[`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md)
shows how.

**Licence.** The RBA puts the material on its website, where the data
file is, under Creative Commons Attribution 4.0 International; see
<https://www.rba.gov.au/copyright/>. The paper itself, from January
2020, carries an older notice that asks for the Bank's consent to
reproduce it.
