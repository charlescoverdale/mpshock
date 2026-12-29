# Miranda-Agrippino-Ricco informationally-robust MP shock

The informationally-robust monetary policy shock from Miranda- Agrippino
and Ricco (2021), constructed as the component of FF4 (fourth federal
funds futures) high-frequency surprises orthogonal to the Fed's
Greenbook information set. Isolates exogenous policy moves from shifts
in the central bank's private information about the economy. Monthly US
series from the Degasperi and Ricco maintained extension.

## Usage

``` r
miranda_agrippino_ricco
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. Informationally-robust MP shock, percentage points.

- info:

  `numeric`. Companion information component, percentage points.

- series:

  `character`. Series identifier `"miranda_agrippino_ricco"`.

## Source

Miranda-Agrippino, S., & Ricco, G. (2021). "The Transmission of Monetary
Policy Shocks." *American Economic Journal: Macroeconomics* 13(3):
74-107. [doi:10.1257/mac.20180124](https://doi.org/10.1257/mac.20180124)
. Updated data:
<https://github.com/riccardo-degasperi/info-policy-surprises>.

## Details

**Construction.** The FF4 surprise at each FOMC announcement (the fourth
federal funds futures contract, about three months ahead) is regressed
on the Fed's Greenbook (since 2010, Tealbook) forecasts for output
growth, inflation and unemployment and on the revisions to them. The
residuals are summed within the month, and the part that the series' own
past predicts is then removed (Miranda-Agrippino and Ricco 2021). Months
without an announcement are zero. November 2008 had no FOMC meeting but
holds 0.061: the Federal Reserve announced on the 25th that it would buy
mortgage-backed securities.

**Extension to 2019.** The published series covers 1991 to 2009.
Degasperi and Ricco (2021), whose note is in the same repository as the
data, extend it by the same method. Greenbook forecasts are released
with a lag of about five years, so the series can only run to the last
released Greenbook: December 2015 when the note was written, and June
2019 in the file bundled here.
