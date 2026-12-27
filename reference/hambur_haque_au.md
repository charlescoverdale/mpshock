# Hambur-Haque Australian monetary policy shock

High-frequency monetary policy surprise for Australia, decomposed into
three components (action, path, and term premium) from the change in the
Australian yield curve around RBA cash-rate decisions. Monthly
frequency; months with no RBA board meeting (each January) are coded
zero.

## Usage

``` r
hambur_haque_au
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. Action factor (current cash-rate surprise), percentage
  points.

- action:

  `numeric`. Current-meeting cash-rate surprise, percentage points on
  the 1-month OIS rate.

- path:

  `numeric`. Forward-guidance surprise, percentage points on the 2-year
  yield.

- term_premium:

  `numeric`. Long-end term-premium surprise, percentage points on the
  10-year yield.

- series:

  `character`. Series identifier `"hambur_haque_au"`.

## Source

Hambur, J., & Haque, Q. (2024). "Can we Use High-Frequency Data to
Better Understand the Effects of Monetary Policy and its Communication?
Yes and No!" *Economic Record* 100(328): 3-43.
[doi:10.1111/1475-4932.12786](https://doi.org/10.1111/1475-4932.12786) .
Data: Reserve Bank of Australia Research Discussion Paper 2023-04,
<https://www.rba.gov.au/publications/rdp/2023/2023-04/>. CC BY 4.0.

## Details

**Identification.** The authors measure how the yield curve, from
overnight indexed swaps and Australian Government Securities, moves
around each decision. An affine term structure model splits the move
into changes in expected short rates and changes in term premia. Two
principal components of the first are rotated into (i) `action`, the
surprise in the current cash rate, and (ii) `path`, news about later
rates that leaves the current one alone. (iii) `term_premium` is the
main component of the change in term premia that the other two do not
explain. `shock` is a copy of `action`.

**Units.** The authors' file holds component scores, whose sign and
scale are arbitrary. The package converts them to percentage points,
with positive meaning tightening, using the contributions published in
Figure 5 of the paper. Each component is stated as its contribution to
the interest rate it moves most: `action` to the 1-month OIS rate
(-0.0732 percentage points per unit of score), `path` to the 2-year
yield (-0.0388) and `term_premium` to the 10-year yield (0.0199). Divide
a column by its factor to recover the original score.

**Missing meetings.** The authors' file has no value for the meetings of
December 2001 and February to August 2002, so those months are `NA`. The
RBA changed the cash rate in December 2001, May 2002 and June 2002.

**Coverage.** April 2001 to December 2019, the whole of the authors'
file.

**Licence.** Published with an RBA Research Discussion Paper under a
Creative Commons Attribution 4.0 International licence.
