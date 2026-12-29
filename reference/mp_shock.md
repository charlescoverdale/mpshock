# Load a monetary policy shock series

Loads a named shock series bundled with the package as a tidy data frame
with class `mp_shock`. Optionally filters by date range.

## Usage

``` r
mp_shock(series, start = NULL, end = NULL)
```

## Arguments

- series:

  Character(1). Name of the series. See
  [`mp_list()`](https://charlescoverdale.github.io/mpshock/reference/mp_list.md)
  for available series.

- start, end:

  Optional `Date` or character (YYYY-MM-DD) filters on the returned
  series. If `NULL`, returns the full bundled span. Text that puts the
  day or month first is an error. Each observation is dated by the first
  day of its month or quarter, so `start = "2008-01-15"` leaves January
  2008 out. A window with no observations gives a warning.

## Value

A data frame with class `c("mp_shock", "data.frame")` and columns:

- `date`: `Date`, first day of the observation month (of the quarter for
  [beckers_au](https://charlescoverdale.github.io/mpshock/reference/beckers_au.md)).

- `shock`: `numeric`, the shock value (see
  [`mp_source()`](https://charlescoverdale.github.io/mpshock/reference/mp_source.md)
  and the per-series help files for units and scaling conventions).

- `series`: `character`, the series identifier.

The object also has attributes: `series`, `frequency`, `units`,
`source_doi`, `source_url`, `license` and `downloaded` (the date of the
source file). They stay with it through filtering,
[`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md)
and
[`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md);
read one with `attr(x, "units")`.

Some series carry additional columns.
[bauer_swanson](https://charlescoverdale.github.io/mpshock/reference/bauer_swanson.md)
returns `mps_raw` alongside `shock` (the orthogonalised surprise);
[miranda_agrippino_ricco](https://charlescoverdale.github.io/mpshock/reference/miranda_agrippino_ricco.md)
returns `info`;
[wu_xia](https://charlescoverdale.github.io/mpshock/reference/wu_xia.md)
returns `shadow_rate` and `effr`;
[ukmpd](https://charlescoverdale.github.io/mpshock/reference/ukmpd.md)
returns `path` and `qe`;
[hambur_haque_au](https://charlescoverdale.github.io/mpshock/reference/hambur_haque_au.md)
returns `action`, `path` and `term_premium`;
[beckers_au](https://charlescoverdale.github.io/mpshock/reference/beckers_au.md)
returns `bt` and `rate_chg`.

## Details

**Aggregation.** All event-study series
([nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md),
[bauer_swanson](https://charlescoverdale.github.io/mpshock/reference/bauer_swanson.md),
[gss_target](https://charlescoverdale.github.io/mpshock/reference/gss_target.md),
[gss_path](https://charlescoverdale.github.io/mpshock/reference/gss_path.md),
[jarocinski_karadi_mp](https://charlescoverdale.github.io/mpshock/reference/jarocinski_karadi_mp.md),
[jarocinski_karadi_cbi](https://charlescoverdale.github.io/mpshock/reference/jarocinski_karadi_cbi.md),
[miranda_agrippino_ricco](https://charlescoverdale.github.io/mpshock/reference/miranda_agrippino_ricco.md),
[ukmpd](https://charlescoverdale.github.io/mpshock/reference/ukmpd.md)
and
[hambur_haque_au](https://charlescoverdale.github.io/mpshock/reference/hambur_haque_au.md))
are at monthly frequency: the surprises of a calendar month are added
up, and months with no announcement are zero. The exception is
[cesa_bianchi_uk](https://charlescoverdale.github.io/mpshock/reference/cesa_bianchi_uk.md),
whose authors follow Gertler and Karadi (2015) and spread each surprise
over two months according to the day of the meeting.

**Missing meetings.** Zero means that there was no announcement in the
month, except in
[cesa_bianchi_uk](https://charlescoverdale.github.io/mpshock/reference/cesa_bianchi_uk.md)
(see below). `NA` means that there was one but the source has no value
for it.
[nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md),
[gss_target](https://charlescoverdale.github.io/mpshock/reference/gss_target.md),
[gss_path](https://charlescoverdale.github.io/mpshock/reference/gss_path.md),
[ukmpd](https://charlescoverdale.github.io/mpshock/reference/ukmpd.md)
and
[hambur_haque_au](https://charlescoverdale.github.io/mpshock/reference/hambur_haque_au.md)
have such months; each help page lists them. The other monthly series
are published by their authors as monthly files, and any zeros in them
are the authors' own. A few of those are announcements that the authors
leave out: September 2001 in
[bauer_swanson](https://charlescoverdale.github.io/mpshock/reference/bauer_swanson.md),
for example.

All 14 zeros in
[cesa_bianchi_uk](https://charlescoverdale.github.io/mpshock/reference/cesa_bianchi_uk.md)
are months in which the Bank of England did announce a decision, October
2008 among them. A month that is not missing can still lack a meeting:
in four months, January 2001 among them,
[nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md)
holds one announcement and leaves out another. Its help page lists them.

To leave months without a meeting out of an estimation, recode their
zeros as `NA` after loading. Do not do this with
[cesa_bianchi_uk](https://charlescoverdale.github.io/mpshock/reference/cesa_bianchi_uk.md):
it would throw away 14 months that had one.

**Scaling.** Units differ across series.
[nakamura_steinsson](https://charlescoverdale.github.io/mpshock/reference/nakamura_steinsson.md)
is rescaled to one-year nominal Treasury-yield equivalents;
[gss_target](https://charlescoverdale.github.io/mpshock/reference/gss_target.md)
and
[gss_path](https://charlescoverdale.github.io/mpshock/reference/gss_path.md)
are in standard deviations;
[bauer_swanson](https://charlescoverdale.github.io/mpshock/reference/bauer_swanson.md)
and most others are in percentage points. See each series' help file.

## See also

[`mp_list()`](https://charlescoverdale.github.io/mpshock/reference/mp_list.md),
[`mp_source()`](https://charlescoverdale.github.io/mpshock/reference/mp_source.md),
[`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md),
[`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md).

## Examples

``` r
ns <- mp_shock("nakamura_steinsson")
head(ns)
#> <mp_shock> nakamura_steinsson [monthly, 6 obs, 2000-02-01 to 2000-07-01]
#>        date      shock
#>  2000-02-01  0.0008308
#>  2000-03-01  0.0056992
#>  2000-04-01  0.0000000
#>  2000-05-01  0.0430389
#>  2000-06-01 -0.0126322
#>  2000-07-01  0.0000000

# Filter to a specific window
ns_gfc <- mp_shock("nakamura_steinsson",
                   start = "2007-01-01", end = "2009-12-31")
```
