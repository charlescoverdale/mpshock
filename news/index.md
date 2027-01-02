# Changelog

## mpshock (development version)

### Headings of stacked series

[`rbind()`](https://rdrr.io/r/base/cbind.html) of two series kept only
the first one’s name, citation and units. A stack now has the names of
both, which [`format()`](https://rdrr.io/r/base/format.html) gives, and
leaves out what they do not share.

[`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
gave every quarter the name of the first series when one series was
joined to the end of another: 92 quarters of `bauer_swanson` were called
`gss_target`. Each quarter now has the name of its own months.
[`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md)
uses both names where it needs a prefix. It gave R’s warning about
replacement length.

### Running totals were read in a way they cannot be

- The README, the paper and the slides added up four series for the
  Federal Reserve and compared where the lines ended:
  `jarocinski_karadi_mp` near -1.2 points in March 2014, the other three
  close to zero. That was no finding. Seven series
  (`nakamura_steinsson`, `bauer_swanson`, `gss_target`, `gss_path`,
  `miranda_agrippino_ricco`, `hambur_haque_au` and `beckers_au`) are
  regression residuals or principal components, which average zero by
  construction. Added up over their own span they come back to zero
  whatever the central bank did. The other six do not.

  The charts now take each series’ own average out first, so every line
  ends at zero, and the text compares the movements only. Numbers quoted
  from the charts change a little: in the crisis `jarocinski_karadi_mp`
  falls by 0.28 points, not 0.35. No claim about direction changes.
  [`?mp_cumulate`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md)
  says which series are affected and shows how to put several in one
  chart. The bundled data and the output of
  [`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md)
  are the same as before.

### A silent loss of data

- [`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md)
  now warns when the rows of your data are three, six or twelve months
  apart and the shock is more frequent. Each row gets the value of its
  own month, so a monthly shock joined to quarterly data lost two months
  in three without a word: `bauer_swanson` for the first quarter of 2008
  came out as -0.143 (January alone), when the quarter adds up to
  -0.003. The result is the same as before. Use
  [`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
  first to count every month.

- [`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md)
  also warns when a quarterly series meets monthly rows. `beckers_au` is
  dated by the first month of the quarter, but the meeting came one or
  two months later: the shock of 4 November 2008 landed in October.
  [`?mp_align`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md)
  shows how to move the dates first. And `fill_zero = TRUE` no longer
  writes zeros when no row matches a quarterly series. With rows dated
  at the end of the quarter, every quarter became 0.

### What zero and missing mean

- The help and the README said that zero means no announcement in the
  month. In `cesa_bianchi_uk` that is wrong for all 14 zeros: the Bank
  of England announced a decision in each of those months, October 2008
  among them. If you followed the advice to recode zeros as `NA`, you
  dropped 14 real observations of that series.
- `nakamura_steinsson` holds only part of the news in four months, not
  just January 2008. January 2001 is 0.002, in the month of a surprise
  half-point cut, because the authors’ sample leaves unscheduled
  meetings out. The help page now lists all four months with the value
  from the authors’ wider file.
- `jarocinski_karadi_mp` counts the Federal Reserve’s press release of
  25 November 2008 on buying mortgage-backed securities, which
  `bauer_swanson`, `nakamura_steinsson` and `gss_target` do not. It
  makes up -0.146 of the -0.352 from September 2008 to June 2009. The
  help and the paper now say so.
- `miranda_agrippino_ricco` has a value for November 2008, a month with
  no meeting, for the same reason. The help said that such months are
  zero.
- `bauer_swanson` was described as “genuinely exogenous”. It is what six
  pieces of public data do not predict, as the same page says further
  down.

### Two series were cut short

- `gss_target` and `gss_path` now run to June 2019, the end of Swanson’s
  sample. They stopped at October 2015. In the workbook the dates of the
  last 29 announcements are stored as text, and the build script dropped
  every row whose date was not a number. **Results change** for any
  sample that reaches past October 2015: the two series go from 292
  months to 336. Values up to October 2015 are the same, apart from two
  missing meetings (see below).

  Every build script now stops if a row does not parse or a month is
  missing.

### Terms of use

- `wu_xia` was labelled as public domain. The Federal Reserve Bank of
  Atlanta holds the copyright; it allows reproduction with attribution,
  not for commercial gain. `ukmpd` was labelled only as a working paper
  supplement. The Bank of England’s terms allow personal use and
  internal non-commercial use, and ask you to request permission for
  anything else. The help pages, the `license` attribute,
  [`mp_source()`](https://charlescoverdale.github.io/mpshock/reference/mp_source.md),
  the README and the new `LICENSE.note` give the terms of every series.

- `beckers_au` and `hambur_haque_au`: the CC BY 4.0 licence is the one
  that the Reserve Bank of Australia gives for its website, where the
  data files are. The help page of `beckers_au` now says so, and says
  that the 2020 paper itself has an older notice.

### Documentation

- The README is shorter. It starts with what a monetary policy shock is,
  helps you to choose a series, and lists the terms of use of each with
  a link.
- The links for `cesa_bianchi_uk` and `cloyne_hurtgen_uk` go to Ambrogio
  Cesa-Bianchi’s new site. The old page only points to the new one. The
  link for `gss_target` and `gss_path` goes to the page that has the
  workbook.
- The paper behind `beckers_au` is called “Credit Spreads, Monetary
  Policy and the Price Puzzle”. The help page and `citation("mpshock")`
  added “in Australia”. They now give its DOI, 10.47688/rdp2020-01, as
  do
  [`mp_list()`](https://charlescoverdale.github.io/mpshock/reference/mp_list.md),
  [`mp_source()`](https://charlescoverdale.github.io/mpshock/reference/mp_source.md)
  and the `source_doi` attribute, which had none.

### Corrected descriptions of the series

These help pages described the authors’ methods wrongly or left
something out. The data are unchanged.

- `cesa_bianchi_uk`: the monthly values are not sums. The authors spread
  each surprise over two months by the day of the meeting, and they
  include *Inflation Report* publications as well as MPC decisions.
- `ukmpd`: the factors come from short sterling futures and gilt yields,
  not from OIS rates or the FTSE 100. The help now says what a value of
  1 means for each factor.
- `cloyne_hurtgen_uk`: the forecasts are of output growth and inflation,
  up to two quarters ahead, not of unemployment as well and up to two
  years.
- `beckers_au`: one of the three credit spreads is for US corporate
  bonds; they are not all domestic. The series was estimated again from
  the RBA’s data file and matches.
- `hambur_haque_au`: the components come from a term structure model
  that separates expected rates from term premia.
- `gss_target` and `gss_path`: the rotation has two zero restrictions,
  not one. All factors come from one estimation over the whole sample.
- `miranda_agrippino_ricco`: after adding up by month, the authors also
  take out what the series’ own past predicts.
- `bauer_swanson`: the slope predictor is the 10-year less the 3-month
  Treasury yield, not less the 2-year. The regression behind the monthly
  file includes March to December 2020, although the authors’ notes say
  that it does not. The zero in September 2001 is an announcement that
  the authors leave out.
- `jarocinski_karadi_mp` and `jarocinski_karadi_cbi`: the zeros in
  September 2001 and May 2010 are announcements that the authors leave
  out.
- `wu_xia`: a claim about the gap to another shadow rate had no source
  and is gone.

### Bug fixes from a second reading

- `rlang` is now installed with the package. On a computer without it,
  every error message was replaced by “there is no package called
  ‘rlang’”.

- Choosing columns, as in `x[c("date", "shock")]`, keeps the units,
  frequency and source of a series. It dropped them, so a quarterly
  series could print as monthly.
  [`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
  keeps them too.

- [`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
  and
  [`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md)
  stop if given two series stacked with
  [`rbind()`](https://rdrr.io/r/base/cbind.html). They added the two
  together.

- [`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md)
  follows the dates. It followed the order of the rows.

- [`mp_shock()`](https://charlescoverdale.github.io/mpshock/reference/mp_shock.md)
  warns when `start` and `end` leave nothing, and
  [`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
  says so if it is given nothing. It stopped with an error about dates.

- [`mp_source()`](https://charlescoverdale.github.io/mpshock/reference/mp_source.md)
  also gives units and terms of use.

- `citation("mpshock")` prints Bauer, Swanson, Wu and Xia. It printed
  “D. Bauer”, “T. Swanson”, “Cynthia Wu” and “Dora Xia” as surnames.

### Corrected claims about other papers

Every paper cited in the help was looked up, and the papers behind
specific claims were read. These claims were wrong:

- Bu, Rogers and Wu (2021) do not argue that months without a meeting
  should be `NA`. In their own monthly model, which uses the sum of the
  shocks so far, such a month adds nothing.
- The post-2013 values of `miranda_agrippino_ricco` do not use Survey of
  Professional Forecasters data. Degasperi and Ricco extend the series
  with the Fed’s own forecasts, by the original method.
- Acosta does not argue that information shocks are an artefact: the
  paper finds that they matter about as much as monetary shocks. Its
  doubt is about using stock prices to tell the two apart.
- Hoesch, Rossi and Sekhposyan (2023) find that the information channel
  has weakened in recent years, not that other orthogonalisations
  differ.
- Krippner (2020) works with the three-factor Wu-Xia model throughout,
  so it does not show that shadow rates depend on the number of factors.
- A 2018 discussion by Ramey could not be traced and is gone.

### Bug fixes

These came from an audit of every exported function and every bundled
series against the authors’ own files. Three series held wrong values,
signs or dates: `nakamura_steinsson`, `hambur_haque_au` and
`beckers_au`. Rerun any work that used them.

- `nakamura_steinsson` is now the policy news shock that Nakamura and
  Steinsson publish, measured over 30 minutes. It held their
  one-day-window version. **Results change** at every meeting: March
  2008 was 0.2044 and is now 0.0381. The two versions correlate at 0.81
  and have opposite signs at 19 of the 106 meetings.

- `hambur_haque_au` is now in percentage points with positive meaning
  tightening, as its help page says. It held the authors’ raw component
  scores, on which a positive action or path value is an easing.
  **Results change** in every column: the action shock for October 2008,
  when the RBA cut by more than markets expected, was 7.90 and is now
  -0.58. The scale factors come from Figure 5 of the paper and are
  listed on the help page.

- `beckers_au` is dated by the first day of the quarter, as documented.
  It was dated by the month of a Board meeting, so joining it to
  quarterly data matched no rows. **Results change**: the first row was
  dated 1994-03-01 and is now 1994-01-01. The shocks are unchanged.

- Meetings with no value at source are now `NA`. They were stored as
  zero, which reads as “no surprise”. **Results change** in 11 months of
  `nakamura_steinsson` (eight of them from August 2008 to June 2009), 8
  of `hambur_haque_au`, 6 of `ukmpd`, and 2 each of `gss_target` and
  `gss_path`. The help pages list them.
  [`mp_list()`](https://charlescoverdale.github.io/mpshock/reference/mp_list.md)
  counts them out of `n`, so `nakamura_steinsson` goes from 170 to 159.

- [`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
  returns `NA` for a quarter with a missing month under `"sum"` and
  `"mean"`; it used to drop the month. **Results change**: the
  `nakamura_steinsson` value for 2008 Q3 was 0 and is now `NA`.

- [`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
  averages interest rate levels whatever the method. The default added
  them up. **Results change**: `effr` in `wu_xia` for 2019 Q4 was 4.69
  and is now 1.56. `method = "end"` no longer returns the end-of-quarter
  shadow rate; the help page says how to get it.

- [`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md)
  returns `NA` in a month whose shock is `NA`. The full sum then carries
  on from the observed shocks; a rolling sum is `NA` while the month is
  in its window. Both used to count the month as zero.

- [`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md)
  matches on the month. A panel dated at the end of the month got `NA`
  in every row, or zero with `fill_zero = TRUE`. **Results change** for
  such panels: `bauer_swanson` on 2008-01-31 was `NA` and is now
  -0.1428. The function warns when nothing matches.

- `mp_align(fill_zero = TRUE)` fills only gaps inside the span of the
  series, and only in shock columns. It also wrote zeros before and
  after the series, in the interest rate columns of `wu_xia`, and over
  missing values in your own column if it was called `shock`.

- [`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md)
  keeps the rows of your data in order. It sorted them by date. A second
  series aligned to the same data arrives as, for example,
  `gss_target_shock`; it used to rename both columns to `shock.x` and
  `shock.y`. The help page said that extra columns always carry the
  series name; they never did, and it now says so.

- Dates given as text must put the year first. `start = "01/02/2008"`
  was read as the year 1 and returned the whole series; it is now an
  error, as are numbers and missing dates.

- `gss_target` and `gss_path` are labelled as standard deviations, in
  the help pages and the `units` attribute. They were labelled as
  percentage points. The values are Swanson’s own and have not changed.

- `rate_chg` in `beckers_au` is documented as the change at one Board
  meeting in the quarter, not over the whole quarter.

- Corrected help pages: `nakamura_steinsson` leaves unscheduled meetings
  out; `gss_path` varied less, not more, at the lower bound;
  `cesa_bianchi_uk` uses three-month sterling futures in a 30-minute
  window; `miranda_agrippino_ricco` starts from fed funds futures and
  removes both the forecasts and their revisions, not only the
  revisions; `jarocinski_karadi_mp` uses five interest rate surprises,
  not one; `ukmpd` leaves press conferences out; the `hambur_haque_au`
  paper had the wrong title; FEDS 2024-011 is by Brennan, Jacobson,
  Matthes and Walker; and Gertler and Karadi (2015) do not code months
  without a meeting as zero.

- The `source_doi` attribute of `bauer_swanson` points to the paper the
  series comes from (10.1086/723574). `citation("mpshock")` gives the
  installed version; it always said 0.1.0.

### Other changes

- `ukmpd` now runs to September 2026 (previously April 2026), rebuilt
  from the Bank of England’s UKMPD workbook updated on 18 December 2026.
  It adds the June, July and September 2026 MPC announcements. The
  Target, Path and QE factors are re-estimated on the longer sample, so
  earlier months revise slightly: by at most 0.00007 percentage points
  for `shock` and 0.0009 for `path` and `qe`, against standard
  deviations of 0.03 to 0.05.

- [`mp_list()`](https://charlescoverdale.github.io/mpshock/reference/mp_list.md)
  reported `wu_xia` as starting in January 1960 with 385 observations.
  The 1960 date came from the `effr` companion column, which runs back
  further than the shadow rate; the shock itself, the first difference
  of the shadow rate, starts in February 1990, and that is what the 385
  counts. `start` and `end` now span the months with a non-missing
  `shock`, the same rows `n` counts, so the three columns agree for
  every series. Only `wu_xia` is affected. Its data are unchanged, and
  `mp_shock("wu_xia")` still returns the full `effr` history.

## mpshock 0.1.2

CRAN release: 2026-11-06

Data refresh. No code changes.

- `jarocinski_karadi_mp` and `jarocinski_karadi_cbi` now run to
  September 2026 (previously January 2024). They were built from
  Jarocinski’s frozen January 2024 snapshot repository; they now come
  from the maintained repository, `jkshocks_update_fed`, which is
  updated after FOMC meetings. Because the policy factor is re-estimated
  on the longer sample, earlier values are revised slightly (the first
  observation moves from 0.0087 to 0.0089).
- `ukmpd` now runs to April 2026 (previously February 2026), from the
  current Bank of England workbook.
- The `wu_xia` source link points to the Atlanta Fed’s new address for
  the Wu-Xia shadow rate page; the old address now returns 404.
- `bauer_swanson` is unchanged: the San Francisco Fed workbook is still
  the 2023 update.

## mpshock 0.1.1

CRAN release: 2026-09-08

- Corrected the source attribution for the `bauer_swanson` series. The
  series is MPS_ORTH, the orthogonalised monetary policy surprise, whose
  construction comes from Bauer and Swanson, “A Reassessment of Monetary
  Policy Surprises and High-Frequency Identification”, NBER
  Macroeconomics Annual 37:87-155 (2023), (10.1086/723574). The package
  previously cited the authors’ other 2023 paper, “An Alternative
  Explanation for the ‘Fed Information Effect’” (American Economic
  Review 113(3):664-700), which addresses the Fed-information-effect
  debate rather than the MPS_ORTH construction. Fixed in the package
  description, `inst/CITATION`, the series documentation, the series
  metadata returned by
  [`mp_list()`](https://charlescoverdale.github.io/mpshock/reference/mp_list.md),
  and the README citation table.

- Added a URL-verification test covering the bundled DOIs, and
  advertised the pkgdown site in `DESCRIPTION`.

## mpshock 0.1.0

CRAN release: 2026-04-21

Initial release. Thirteen monetary policy shock and stance series
bundled across three countries.

### United States (8 series)

- `nakamura_steinsson`: policy news shock from Nakamura and Steinsson
  (2018), monthly 2000-02 to 2014-03. Harvard Dataverse CC0 1.0.
- `bauer_swanson`: orthogonalised monetary policy surprise (MPS_ORTH)
  from Bauer and Swanson (2023), monthly 1988-02 to 2023-12. SF Fed
  research data.
- `gss_target`: Federal Funds Rate factor from the Swanson (2021)
  extension of Gurkaynak, Sack, and Swanson (2005), monthly 1991-07 to
  2015-10.
- `gss_path`: Forward Guidance factor from the Swanson (2021) extension,
  monthly 1991-07 to 2015-10.
- `jarocinski_karadi_mp`: pure monetary policy shock from Jarocinski and
  Karadi (2020), monthly 1990-02 to 2024-01.
- `jarocinski_karadi_cbi`: central bank information shock from
  Jarocinski and Karadi (2020), monthly 1990-02 to 2024-01.
- `miranda_agrippino_ricco`: informationally-robust monetary policy
  shock from Miranda-Agrippino and Ricco (2021), monthly 1991-01 to
  2019-06.
- `wu_xia`: shadow federal funds rate from Wu and Xia (2016), monthly
  1960-01 to 2022-02. US Federal Reserve research output, public domain.

### United Kingdom (3 series)

- `ukmpd`: UK Monetary Policy Event-Study Database from Braun,
  Miranda-Agrippino, and Saha (2025), three-factor decomposition
  (Target, Path, QE), monthly 1997-06 onwards, live-maintained by the
  Bank of England.
- `cesa_bianchi_uk`: UK high-frequency surprise from Cesa-Bianchi,
  Thwaites, and Vicondoa (2020), monthly 1997-06 to 2015-01.
- `cloyne_hurtgen_uk`: UK narrative monetary policy shock from Cloyne
  and Hurtgen (2016), bundled via the Cesa-Bianchi-Thwaites-Vicondoa
  re-compilation, monthly 1997-06 to 2009-02.

### Australia (2 series)

- `hambur_haque_au`: three-component Australian high-frequency surprise
  (action, path, term premium) from Hambur and Haque (2023, RDP
  2023-04), monthly 2001-04 to 2019-12. RBA research output, CC BY 4.0.
- `beckers_au`: Australian narrative monetary policy shock (Bishop-
  Tulip plus credit spreads) from Beckers (2020, RDP 2020-01), quarterly
  1994-Q1 to 2018-Q4. RBA research output, CC BY 4.0.

### Functions

- [`mp_shock()`](https://charlescoverdale.github.io/mpshock/reference/mp_shock.md)
  loads a named series as a tidy data frame with class `mp_shock`.
- [`mp_list()`](https://charlescoverdale.github.io/mpshock/reference/mp_list.md)
  returns a metadata table of available series.
- [`mp_source()`](https://charlescoverdale.github.io/mpshock/reference/mp_source.md)
  returns the citation and source URL for a series.
- [`mp_align()`](https://charlescoverdale.github.io/mpshock/reference/mp_align.md)
  aligns a series to a target data frame by date.
- [`mp_to_quarterly()`](https://charlescoverdale.github.io/mpshock/reference/mp_to_quarterly.md)
  aggregates monthly series to quarterly frequency.
- [`mp_cumulate()`](https://charlescoverdale.github.io/mpshock/reference/mp_cumulate.md)
  computes cumulative or rolling-window shock sums.
- S3 [`print()`](https://rdrr.io/r/base/print.html) and
  [`format()`](https://rdrr.io/r/base/format.html) methods for
  `mp_shock` objects.
