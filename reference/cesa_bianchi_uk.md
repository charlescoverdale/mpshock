# Cesa-Bianchi-Thwaites-Vicondoa UK high-frequency shock

High-frequency monetary policy surprise for the United Kingdom: changes
in three-month sterling futures in a 30-minute window around MPC
decisions and *Inflation Report* publications. Monthly, with each
surprise spread over two months.

## Usage

``` r
cesa_bianchi_uk
```

## Format

A data frame with columns:

- date:

  `Date`. First day of the observation month.

- shock:

  `numeric`. UK HFI surprise, percentage points.

- series:

  `character`. Series identifier `"cesa_bianchi_uk"`.

## Source

Cesa-Bianchi, A., Thwaites, G., & Vicondoa, A. (2020). "Monetary policy
transmission in the United Kingdom: A high frequency identification
approach." *European Economic Review* 123: 103375.
[doi:10.1016/j.euroecorev.2020.103375](https://doi.org/10.1016/j.euroecorev.2020.103375)
. Data: <https://sites.google.com/site/ambropo/publications>.

## Details

**Identification.** The surprise is the change in the rate implied by
the second three-month sterling future, from 10 minutes before the event
to 20 minutes after. The events are the MPC's rate decisions and the
publication of its quarterly *Inflation Report*. This is how the
authors' working paper (Bank of England Staff Working Paper 615)
describes them; the published version was not checked.

**Timing.** The monthly values are not sums. The authors follow Gertler
and Karadi (2015), who spread a surprise over the month after it: a
surprise on the 10th of a 30-day month counts for about two thirds in
that month and for the rest in the next. A turning point can therefore
show a month later than in
[ukmpd](https://charlescoverdale.github.io/mpshock/reference/ukmpd.md),
which adds up the surprises of each calendar month.

**Zeros.** They are the authors' own. One is October 2008, when the MPC
cut Bank Rate at an unscheduled meeting on 8 October.

**Coverage.** The file stops in January 2015. For later years use
[ukmpd](https://charlescoverdale.github.io/mpshock/reference/ukmpd.md),
which is still updated.
