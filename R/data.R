#' Nakamura-Steinsson policy news shock
#'
#' The monthly policy news shock series from Nakamura and Steinsson (2018).
#' Each monthly observation is the sum of high-frequency FOMC-event
#' surprises occurring within the month. The surprise at each FOMC
#' announcement is the first principal component of changes in five
#' interest-rate futures (Fed Funds and Eurodollar) in a 30-minute window
#' bracketing the announcement. Months with no FOMC announcement are coded
#' as zero; months with an announcement the authors leave out are `NA`.
#'
#' @details
#' **Scaling.** The scale of a principal component is arbitrary. The authors
#' set it so that a shock of 1 raises the one-year nominal Treasury yield by
#' one percentage point. Magnitudes are therefore not directly comparable to
#' surprises in a single futures contract.
#'
#' **Interpretation caveat.** NS frame their policy-news shock as
#' evidence of a "Fed information effect": hawkish surprises raise
#' private-sector growth forecasts. Bauer and Swanson (2023, *American
#' Economic Review* 113(3), \doi{10.1257/aer.20201220})
#' argue the pattern is better explained by the Fed and professional
#' forecasters reacting to the same pre-meeting public data ("Fed
#' response to news"). Users estimating causal macro effects of policy
#' should consider [bauer_swanson] (MPS_ORTH) or
#' [miranda_agrippino_ricco] as alternatives that address this bias.
#'
#' **Meetings left out.** This is the authors' baseline sample of 106
#' scheduled meetings. It leaves out every unscheduled meeting and the peak
#' of the financial crisis, July 2008 to June 2009. The shock is `NA` in the
#' 11 months whose announcements are all left out: April 2001, September
#' 2001, August, September, October and December 2008, January, March, April
#' and June 2009, and May 2010.
#'
#' **Months that hold only part of the news.** Four months had a scheduled
#' meeting and an unscheduled announcement as well, and hold the value for the
#' scheduled one alone. January 2001 matters most: it reads as almost no
#' surprise, in the month of the unscheduled half-point cut of 3 January. The
#' authors' file `PolicyNewsShocksWeb.xlsx`, on Jon Steinsson's page at
#' Berkeley (<https://eml.berkeley.edu/~jsteinsson/papers/PolicyNewsShocksWeb.xlsx>),
#' has a second series from 1995 with most of the announcements left out here:
#'
#' | Month | Here | Second series, all announcements | Left out here |
#' |---|---|---|---|
#' | January 2001 | 0.002 | -0.134 | 3 January |
#' | August 2007 | -0.007 | 0.025 | 10 and 17 August |
#' | January 2008 | -0.073 | -0.084 | 22 January |
#' | March 2008 | 0.038 | 0.050 | 11 March |
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. Policy news shock, scaled to one-year
#'     Treasury-yield equivalents (percentage points).}
#'   \item{series}{`character`. Series identifier `"nakamura_steinsson"`.}
#' }
#'
#' @source Nakamura, E., & Steinsson, J. (2018). "High-Frequency
#'   Identification of Monetary Non-Neutrality: The Information Effect."
#'   *Quarterly Journal of Economics* 133(3): 1283-1330.
#'   \doi{10.1093/qje/qjy004}. Replication archive on Harvard Dataverse:
#'   \url{https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/HZOXKN}
#'   (CC0 1.0 Universal public domain dedication).
"nakamura_steinsson"

#' Bauer-Swanson orthogonalised monetary policy surprise
#'
#' The monthly orthogonalised monetary policy surprise series (MPS_ORTH)
#' from Bauer and Swanson (2023), with the raw MPS alongside. The
#' orthogonalised series removes what six pieces of public economic
#' information, available before each FOMC meeting, could have predicted.
#'
#' @details
#' **Orthogonalisation.** MPS_ORTH is the OLS residual from regressing
#' the raw MPS on six pre-announcement predictors: surprise in the most
#' recent nonfarm payrolls release, trailing 12-month employment growth,
#' log S&P 500 change over the prior three months, change in the slope of
#' the Treasury yield curve over the same window, log change in the
#' Bloomberg Commodity Spot Price index over the same window, and the
#' option-implied skewness of the 10-year Treasury yield. Bauer and Swanson
#' (2023) define each one next to their equation 14. The monthly file, which is
#' the one bundled here, measures the slope in another way than the paper: as
#' the 10-year less the 3-month Treasury yield, not as the second principal
#' component of 1-to-10-year zero-coupon yields.
#'
#' **Relation to [nakamura_steinsson].** Both series use a first
#' principal component of tight-window futures surprises. MPS_ORTH
#' additionally removes predictability from public data, which Bauer-
#' Swanson argue isolates the policy shock from the "Fed response to
#' news" that NS attribute to a Fed information effect.
#'
#' **What stays in.** The six predictors are public data. Anything the
#' announcement reveals that they do not predict, including any private
#' information of the Fed's, stays in MPS_ORTH. Hoesch, Rossi, and
#' Sekhposyan (2023, \doi{10.1257/mac.20200068}) find that this information
#' channel was important historically and is much weaker in recent years.
#'
#' **March to December 2020.** The notes in the source workbook say that
#' MPS_ORTH is not calculated for these months, because the regression that
#' produces it leaves them out, and recommend dropping them or using the raw MPS
#' (`mps_raw`) instead. The workbook's monthly sheet has values there all the
#' same, and `shock` carries them unchanged: March 2020 is -0.378, the largest
#' in the series. The months are in the regression too. Run on all 300 months
#' with an announcement, it gives the authors' monthly column exactly; without
#' March to December 2020, the other months would move by up to 0.04.
#'
#' **September 2001.** Zero, as in the authors' monthly sheet, but not for want
#' of an announcement. They leave out the one of 17 September 2001, made before
#' markets opened for the first time since the attacks of 11 September.
#'
#' **Vintage.** The authors' update of 11 October 2024, which runs to December
#' 2023 and was still the current one in December 2026.
#'
#' **Terms.** The San Francisco Fed allows reproduction that is credited to it
#' and not for private gain; see <https://www.frbsf.org/site-policies>.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. Orthogonalised MPS, percentage points.}
#'   \item{mps_raw}{`numeric`. Raw high-frequency MPS summed within the
#'     month, percentage points.}
#'   \item{series}{`character`. Series identifier `"bauer_swanson"`.}
#' }
#'
#' @source Bauer, M. D., & Swanson, E. T. (2023). "A Reassessment of
#'   Monetary Policy Surprises and High-Frequency Identification."
#'   *NBER Macroeconomics Annual* 37: 87-155. \doi{10.1086/723574}.
#'   Data: \url{https://www.frbsf.org/research-and-insights/data-and-indicators/monetary-policy-surprises/}.
"bauer_swanson"

#' GSS target factor (Swanson extended)
#'
#' The Federal Funds Rate factor from Swanson's (2021) three-factor
#' decomposition of high-frequency FOMC surprises, the direct extension
#' of the original "target" factor in Gurkaynak, Sack, and Swanson (2005).
#' Event-level factor values are summed within calendar months; months
#' with no FOMC announcement are coded as zero.
#'
#' @details
#' **Units.** Swanson scales the factors to standard deviations, not
#' percentage points. A value of 1 is one standard deviation of the target
#' factor over the meetings from July 1991 to December 2008. The path factor
#' is scaled over the whole sample instead, July 1991 to June 2019.
#'
#' **Identification.** Swanson (2021) takes the first three principal
#' components of the changes in federal funds futures, Eurodollar futures and
#' Treasury yields in a 30-minute window around each FOMC announcement. The paper then
#' rotates them so that (i) forward guidance and (ii) asset purchases have no
#' effect on the current federal funds rate, and (iii) the asset purchase
#' factor is as small as possible before the policy rate reached zero, from 1991
#' to 2008. All three factors come from one estimation over the whole sample,
#' so new meetings cannot simply be added to the end of the series.
#'
#' **Relation to GSS 2005.** Gurkaynak, Sack, and Swanson (2005) have two
#' factors, target and path. The third, for large-scale asset purchases, is
#' Swanson's addition. It is not bundled here; the workbook has it.
#'
#' **Monthly aggregation.** Event-level factors are summed within
#' calendar months. Months with no FOMC announcement are coded 0. September
#' 2001 and May 2010 are `NA`: the FOMC met and issued a statement, but
#' Swanson's file has no row for it. To tell "no meeting"
#' from "a meeting with no surprise", recode the months without a meeting as
#' `NA` before estimation.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. GSS target factor, standard deviations.}
#'   \item{series}{`character`. Series identifier `"gss_target"`.}
#' }
#'
#' @source Swanson, E. T. (2021). "Measuring the Effects of Federal
#'   Reserve Forward Guidance and Asset Purchases on Financial Markets."
#'   *Journal of Monetary Economics* 118: 32-53.
#'   \doi{10.1016/j.jmoneco.2020.09.003}. Data:
#'   \url{https://sites.socsci.uci.edu/~swanson2/researchpublished.html}. Original two-factor
#'   decomposition: Gurkaynak, R. S., Sack, B., and Swanson, E. T.
#'   (2005), *International Journal of Central Banking* 1(1): 55-93.
"gss_target"

#' GSS path factor (Swanson extended)
#'
#' The Forward Guidance factor from Swanson's (2021) three-factor
#' decomposition of high-frequency FOMC surprises, the direct extension
#' of the original "path" factor in Gurkaynak, Sack, and Swanson (2005).
#' Event-level factor values are summed within calendar months; months
#' with no FOMC announcement are coded as zero.
#'
#' @details
#' See [gss_target] for units, identification, rotation sensitivity, and
#' aggregation details; the same caveats apply to both factors since
#' they come from a joint rotation. September 2001 and May 2010 are `NA`
#' here too.
#'
#' **By period.** The standard deviation of the path factor over the 241
#' announcements is 1 by construction: 1.08 before 2009, 0.84 from 2009 to
#' October 2015, when the policy rate was at its lower bound, and 0.75 after
#' that.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. GSS path factor, standard deviations.}
#'   \item{series}{`character`. Series identifier `"gss_path"`.}
#' }
#'
#' @source Swanson, E. T. (2021). "Measuring the Effects of Federal
#'   Reserve Forward Guidance and Asset Purchases on Financial Markets."
#'   *Journal of Monetary Economics* 118: 32-53.
#'   \doi{10.1016/j.jmoneco.2020.09.003}. Data:
#'   \url{https://sites.socsci.uci.edu/~swanson2/researchpublished.html}.
"gss_path"

#' Jarocinski-Karadi pure monetary policy shock
#'
#' The "pure" monetary policy shock from Jarocinski and Karadi (2020),
#' identified via sign restrictions on the joint response of short-term
#' interest rates and stock prices around FOMC announcements. The median
#' decomposition allows the MP and information shocks to co-occur.
#' Monthly US series from the authors' maintained update.
#'
#' @details
#' **Identification.** Two high-frequency surprises enter, both in
#' 30-minute windows around FOMC announcements: an interest rate surprise
#' and the S&P 500. In the maintained update the interest rate surprise is
#' the first principal component of five futures surprises at horizons from
#' one month to one year (MP1, FF4 and ED2 to ED4). A 2-shock SVAR is
#' identified by sign restrictions: a positive MP shock raises rates and
#' lowers stocks (negative co-movement); a positive CB-information shock
#' raises both (positive co-movement).
#'
#' **Median vs poor-man's decomposition.** The "poor-man's" variant sorts
#' events by sign pattern and assigns each surprise wholly to one shock.
#' The median variant solves the set-identified problem and picks the
#' rotation whose impulse responses lie at the median of admissible
#' rotations; both shocks can co-occur at every event. `mpshock` uses
#' the median version (`MP_median`, `CBI_median`). Results are
#' set-identified, not point-identified: users should report robustness
#' across rotations.
#'
#' **Licence.** The repository puts the data under a Creative Commons
#' Attribution 4.0 International licence.
#'
#' **Dropped announcements.** The update leaves out an announcement with no
#' S&P 500 reading. In January 2008, October 2008, May 2010 and March 2020
#' the two shocks therefore do not add up to the month's interest rate
#' surprise. The zeros in September 2001 and May 2010 are announcements left
#' out, not months without one.
#'
#' **An announcement that other series do not count.** The file includes the
#' Federal Reserve's press release of 25 November 2008 on buying mortgage-backed
#' securities, which did not come from an FOMC meeting. [bauer_swanson],
#' [nakamura_steinsson] and [gss_target] have zero in that month. The release
#' alone is -0.146, out of -0.352 for September 2008 to June 2009, so allow for
#' it when you compare the series over the financial crisis.
#'
#' **Critiques.** Acosta (2021, "The Perceived Causes of Monetary Policy
#' Surprises", working paper) notes that stock
#' returns and interest rate surprises are negatively correlated at high
#' frequency, which leaves a limited role for stock prices in
#' telling the two shocks apart. Using newspaper text instead, the paper finds
#' information shocks about as important as monetary shocks. Bauer and
#' Swanson (2023, \doi{10.1257/aer.20201220}) argue instead that what looks
#' like an information effect is the Fed and private forecasters responding
#' to the same public news.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. Pure MP shock (MP_median), percentage
#'     points.}
#'   \item{series}{`character`. Series identifier
#'     `"jarocinski_karadi_mp"`.}
#' }
#'
#' @source Jarocinski, M., & Karadi, P. (2020). "Deconstructing Monetary
#'   Policy Surprises: The Role of Information Shocks." *American
#'   Economic Journal: Macroeconomics* 12(2): 1-43.
#'   \doi{10.1257/mac.20180090}. Updated data:
#'   \url{https://github.com/marekjarocinski/jkshocks_update_fed}.
"jarocinski_karadi_mp"

#' Jarocinski-Karadi central bank information shock
#'
#' The "central bank information" shock from Jarocinski and Karadi
#' (2020), identified alongside the pure MP shock by sign restrictions
#' on the joint rate-stock response. The information shock moves short
#' rates and stock prices in the same direction, interpreted as the
#' central bank revealing private information about the economy.
#' Monthly US series from the authors' maintained update.
#'
#' @details
#' See [jarocinski_karadi_mp] for the full identification scheme and
#' caveats. The information shock is the companion component: if markets
#' interpret a hawkish rate surprise as a sign the Fed has seen positive
#' economic news, stocks rise rather than fall.
#'
#' **Controversy.** Whether announcements move beliefs about the economy in
#' this way is disputed: see the critiques in [jarocinski_karadi_mp], which
#' point in opposite directions.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. CB information shock (CBI_median),
#'     percentage points.}
#'   \item{series}{`character`. Series identifier
#'     `"jarocinski_karadi_cbi"`.}
#' }
#'
#' @source Jarocinski, M., & Karadi, P. (2020). "Deconstructing Monetary
#'   Policy Surprises: The Role of Information Shocks." *American
#'   Economic Journal: Macroeconomics* 12(2): 1-43.
#'   \doi{10.1257/mac.20180090}. Updated data:
#'   \url{https://github.com/marekjarocinski/jkshocks_update_fed}.
"jarocinski_karadi_cbi"

#' Miranda-Agrippino-Ricco informationally-robust MP shock
#'
#' The informationally-robust monetary policy shock from Miranda-
#' Agrippino and Ricco (2021), constructed as the component of FF4
#' (fourth federal funds futures) high-frequency surprises orthogonal to
#' the Fed's Greenbook information set. Isolates exogenous policy moves
#' from shifts in the central bank's private information about the
#' economy. Monthly US series from the Degasperi and Ricco maintained
#' extension.
#'
#' @details
#' **Construction.** The FF4 surprise at each FOMC announcement (the fourth
#' federal funds futures contract, about three months ahead) is regressed on the
#' Fed's Greenbook (since 2010, Tealbook) forecasts for output growth, inflation
#' and unemployment and on the revisions to them. The residuals are summed
#' within the month, and the part that the series' own past predicts is then
#' removed (Miranda-Agrippino and Ricco 2021). Months without an announcement
#' are zero. November 2008 had no FOMC meeting but holds 0.061: the Federal
#' Reserve announced on the 25th that it would buy mortgage-backed securities.
#'
#' **Extension to 2019.** The published series covers 1991 to 2009.
#' Degasperi and Ricco (2021), whose note is in the same repository as the
#' data, extend it by the same method. Greenbook forecasts are released with
#' a lag of about five years, so the series can only run to the last released
#' Greenbook: December 2015 when the note was written, and June 2019 in the
#' file bundled here.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. Informationally-robust MP shock, percentage
#'     points.}
#'   \item{info}{`numeric`. Companion information component, percentage
#'     points.}
#'   \item{series}{`character`. Series identifier
#'     `"miranda_agrippino_ricco"`.}
#' }
#'
#' @source Miranda-Agrippino, S., & Ricco, G. (2021). "The Transmission
#'   of Monetary Policy Shocks." *American Economic Journal:
#'   Macroeconomics* 13(3): 74-107. \doi{10.1257/mac.20180124}. Updated
#'   data:
#'   \url{https://github.com/riccardo-degasperi/info-policy-surprises}.
"miranda_agrippino_ricco"

#' Wu-Xia shadow federal funds rate
#'
#' The monthly Wu-Xia shadow federal funds rate from Wu and Xia (2016),
#' published by the Federal Reserve Bank of Atlanta. The shadow rate is the
#' short rate implied by the authors' term structure model. When the federal
#' funds rate is at its lower bound (2008-12 to 2015-12, and from 2020-03)
#' the shadow rate can go below it, and is used to summarise the stance of
#' policy. The effective federal funds rate (`effr`) is included for reference.
#'
#' @details
#' **Stance vs shock.** The shadow rate is a **stance measure**, not a
#' policy shock. The `shock` column is the first difference of
#' `shadow_rate` and is provided for pipeline compatibility with other
#' series in the package. It conflates genuine policy news with Kalman-
#' filter revisions of the latent state. Users estimating shock IRFs
#' should prefer an event-study series ([nakamura_steinsson],
#' [bauer_swanson], [miranda_agrippino_ricco]) and reserve `wu_xia`
#' for characterising the zero-lower-bound policy stance.
#'
#' **Model sensitivity.** Krippner (2020, *Journal of Money, Credit and
#' Banking* 52(4), \doi{10.1111/jmcb.12613}) shows that estimates from the
#' Wu-Xia model are sensitive to minor choices in estimation. In the working
#' paper version those are the lower bound and whether 30-year rates are
#' included. Check a result that relies on Wu-Xia alone against another
#' shadow-rate series.
#'
#' **Vintage.** The series ends in February 2022. The Atlanta Fed suspended
#' updates in April 2022, for as long as the target range for the federal funds
#' rate is above 0 to 0.25 percent.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. First difference of shadow rate (percentage
#'     points per annum).}
#'   \item{shadow_rate}{`numeric`. Wu-Xia shadow federal funds rate at
#'     last business day of the month (percentage points per annum).}
#'   \item{effr}{`numeric`. Effective federal funds rate at last business
#'     day of the month (percentage points per annum).}
#'   \item{series}{`character`. Series identifier `"wu_xia"`.}
#' }
#'
#' @source Wu, J. C., & Xia, F. D. (2016). "Measuring the Macroeconomic
#'   Impact of Monetary Policy at the Zero Lower Bound." *Journal of
#'   Money, Credit and Banking* 48(2-3): 253-291.
#'   \doi{10.1111/jmcb.12300}. Data:
#'   \url{https://www.atlantafed.org/research-and-data/data/wu-xia-shadow-federal-funds-rate}.
#'   Copyright Federal Reserve Bank of Atlanta, which allows reproduction with
#'   attribution, not for commercial gain:
#'   <https://www.atlantafed.org/en/terms-of-use>.
"wu_xia"

#' UK Monetary Policy Event-Study Database (Braun-Miranda-Agrippino-Saha)
#'
#' The UK equivalent of the Swanson (2021) three-factor decomposition: a
#' principal-component rotation of high-frequency surprises in short-sterling
#' futures and gilt yields around Bank of England MPC announcements. Bundled at
#' monthly
#' frequency; months with no MPC announcement are coded zero, and months
#' whose only announcement is missing from the database are `NA`.
#'
#' @details
#' **Three factors.** The UK Monetary Policy Event-Study Database (UKMPD)
#' takes three principal components of the surprises in the first four
#' three-month sterling futures (SONIA futures since 2021) and the 2-, 5- and
#' 10-year gilt yields. It rotates them into Target (Bank Rate), Path (forward
#' guidance) and QE (asset purchases), on Swanson's (2021) restrictions. The
#' package bundles `shock = Target`, with `path` and `qe` as additional columns.
#' The database also has surprises in OIS rates, share prices and exchange
#' rates; they do not enter the factors and are not bundled.
#'
#' **Units.** A positive value is a tightening. The factors are scaled so that a
#' Target of 1 moves the first futures contract by one percentage point; a Path
#' of 1 does the same to the fourth contract, about a year ahead, and a QE of 1
#' to the 10-year gilt yield. (A regression of the database's own surprises on
#' the three factors gives 1.00, 1.02 and 1.00.) The first contract is a
#' three-month rate, so Target covers a slightly longer horizon than its US
#' counterpart.
#'
#' **Press conferences.** The database also covers press conferences for
#' the Inflation Report and Monetary Policy Report. The package leaves
#' those rows out and sums MPC announcements only.
#'
#' **Missing meetings.** The Bank's file has no data for seven MPC
#' announcements, because of gaps in the market data or a 7am publication
#' time. July 1998, March 2001, April 2003, and May, August and November
#' 2020 are therefore `NA`. The seventh, the cut of 11 March 2020, is
#' missing from March 2020, which holds the sum of that month's other two
#' announcements.
#'
#' **Vintage.** The Bank's revision of September 2026. The page linked below has
#' any later one.
#'
#' **Earlier years.** All three UK series here start in June 1997. The original
#' Cloyne and Hurtgen (2016) data start in 1975.
#'
#' **Terms.** The workbook states no licence of its own. The Bank's general
#' terms allow personal use and internal, non-commercial use within an
#' organisation, and ask you to request permission for anything else; see
#' <https://www.bankofengland.co.uk/legal>. The underlying prices are from LSEG,
#' and the Bank sends anybody who wants to re-use those to LSEG.
#'
#' If you publish work that rests on this series, take your own copy from the Bank's
#' page below.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. Target factor, percentage points on the first
#'     three-month futures contract.}
#'   \item{path}{`numeric`. Path factor, percentage points on the fourth
#'     three-month futures contract.}
#'   \item{qe}{`numeric`. QE factor, percentage points on the 10-year gilt
#'     yield.}
#'   \item{series}{`character`. Series identifier `"ukmpd"`.}
#' }
#'
#' @source Braun, R., Miranda-Agrippino, S., & Saha, T. (2025).
#'   "Measuring Monetary Policy in the UK: The UK Monetary Policy
#'   Event-Study Database." *Journal of Monetary Economics* 149.
#'   \doi{10.1016/j.jmoneco.2024.103645}. Data:
#'   \url{https://www.bankofengland.co.uk/working-paper/2023/measuring-monetary-policy-in-the-uk-ukmpd}.
"ukmpd"

#' Cesa-Bianchi-Thwaites-Vicondoa UK high-frequency shock
#'
#' High-frequency monetary policy surprise for the United Kingdom: changes in
#' three-month sterling futures in a 30-minute window around MPC decisions and
#' *Inflation Report* publications. Monthly, with each surprise spread over two
#' months.
#'
#' @details
#' **Identification.** The surprise is the change in the rate implied by the
#' second three-month sterling future, from 10 minutes before the event to 20
#' minutes after. The events are the MPC's rate decisions and the publication
#' of its quarterly *Inflation Report*. This is how the final manuscript, on
#' Ambrogio Cesa-Bianchi's page, describes them.
#'
#' **Timing.** The monthly values are not sums. The authors follow Gertler and
#' Karadi (2015), who spread a surprise over the month after it: a surprise on
#' the 10th of a 30-day month counts for about two thirds in that month and for
#' the rest in the next. A turning point can therefore show a month later than
#' in [ukmpd], which adds up the surprises of each calendar month.
#'
#' **Zeros.** They are the authors' own, and none of them means that there was
#' no announcement. The MPC announced a decision in every one of the 14 months:
#' June 2000, April 2001, September 2002, July and September 2006, October 2008,
#' April 2010, January, June, July and August 2011, January 2012, and April and
#' October 2014. In October 2008 it cut Bank Rate at an unscheduled meeting on
#' the 8th. Do not recode these zeros as missing.
#'
#' **Coverage.** The file stops in January 2015. For later years use [ukmpd],
#' which is still updated.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. UK HFI surprise, percentage points.}
#'   \item{series}{`character`. Series identifier `"cesa_bianchi_uk"`.}
#' }
#'
#' @source Cesa-Bianchi, A., Thwaites, G., & Vicondoa, A. (2020).
#'   "Monetary policy transmission in the United Kingdom: A high
#'   frequency identification approach." *European Economic Review*
#'   123: 103375. \doi{10.1016/j.euroecorev.2020.103375}. Data:
#'   \url{https://ambrogiocesabianchi.com/publications.html}.
"cesa_bianchi_uk"

#' Cloyne-Hurtgen UK narrative monetary policy shock
#'
#' Narrative Romer-Romer-style monetary policy shock for the United
#' Kingdom. Changes in Bank Rate are purged of their systematic response to
#' forecasts, leaving the part that policymakers' information does not
#' explain. Monthly frequency.
#'
#' @details
#' **Narrative identification.** Cloyne and Hurtgen (2016) regress the change in
#' Bank Rate at each policy decision on what policymakers knew at the time:
#' forecasts of output growth and inflation for the current quarter and the two
#' ahead, the revisions to them, the previous quarter's data, unemployment in
#' the three months before, and the level of interest rates two weeks before.
#' The forecasts are the Bank of England's *Inflation Report* projections from
#' 1993 and those of the National Institute of Economic and Social Research
#' before that. The residual is the shock. (This follows the working paper, Bank
#' of England Staff Working Paper 493.)
#'
#' **Which version.** The original paper covers 1975 to 2007. The series here
#' is the column headed "Extension of Cloyne and Hurtgen (2016)" in the workbook
#' of Cesa-Bianchi, Thwaites, and Vicondoa (2020), which starts in June 1997 and
#' runs to February 2009. For the original data, see openICPSR project 114114.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. UK narrative shock, percentage points.}
#'   \item{series}{`character`. Series identifier `"cloyne_hurtgen_uk"`.}
#' }
#'
#' @source Cloyne, J., & Hurtgen, P. (2016). "The Macroeconomic Effects
#'   of Monetary Policy: A New Measure for the United Kingdom."
#'   *American Economic Journal: Macroeconomics* 8(4): 75-102.
#'   \doi{10.1257/mac.20150093}. Data: workbook of Cesa-Bianchi, Thwaites, and
#'   Vicondoa (2020, \doi{10.1016/j.euroecorev.2020.103375}),
#'   \url{https://ambrogiocesabianchi.com/publications.html}.
"cloyne_hurtgen_uk"

#' Hambur-Haque Australian monetary policy shock
#'
#' High-frequency monetary policy surprise for Australia, decomposed
#' into three components (action, path, and term premium) from the change in
#' the Australian yield curve around RBA cash-rate decisions. Monthly
#' frequency; months with no RBA board meeting (each January) are coded
#' zero.
#'
#' @details
#' **Identification.** The authors measure how the yield curve, from overnight
#' indexed swaps and Australian Government Securities, moves around each
#' decision. An affine term structure model splits the move into changes in
#' expected short rates and changes in term premia. Two principal components of
#' the first are rotated into (i) `action`, the surprise in the current cash
#' rate, and (ii) `path`, news about later rates that leaves the current one
#' alone. (iii) `term_premium` is the main component of the change in term
#' premia that the other two do not explain. `shock` is a copy of `action`.
#'
#' **Units.** The authors' file holds component scores, whose sign and
#' scale are arbitrary. The package converts them to percentage points, with
#' positive meaning tightening, using the contributions published in Figure
#' 5 of the paper. Each component is stated as its contribution to the
#' interest rate it moves most: `action` to the 1-month OIS rate (-0.0732
#' percentage points per unit of score), `path` to the 2-year yield
#' (-0.0388) and `term_premium` to the 10-year yield (0.0199). Divide a
#' column by its factor to recover the original score.
#'
#' **Missing meetings.** The authors' file has no value for the meetings of
#' December 2001 and February to August 2002, so those months are `NA`. The
#' RBA changed the cash rate in December 2001, May 2002 and June 2002.
#'
#' **Coverage.** April 2001 to December 2019, the whole of the authors' file.
#'
#' **Licence.** Published with an RBA Research Discussion Paper under a Creative
#' Commons Attribution 4.0 International licence.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation month.}
#'   \item{shock}{`numeric`. Action factor (current cash-rate surprise),
#'     percentage points.}
#'   \item{action}{`numeric`. Current-meeting cash-rate surprise,
#'     percentage points on the 1-month OIS rate.}
#'   \item{path}{`numeric`. Forward-guidance surprise, percentage points on
#'     the 2-year yield.}
#'   \item{term_premium}{`numeric`. Long-end term-premium surprise,
#'     percentage points on the 10-year yield.}
#'   \item{series}{`character`. Series identifier `"hambur_haque_au"`.}
#' }
#'
#' @source Hambur, J., & Haque, Q. (2024). "Can we Use High-Frequency Data
#'   to Better Understand the Effects of Monetary Policy and its
#'   Communication? Yes and No!" *Economic Record* 100(328): 3-43.
#'   \doi{10.1111/1475-4932.12786}. Data:
#'   Reserve Bank of Australia Research Discussion Paper 2023-04,
#'   \url{https://www.rba.gov.au/publications/rdp/2023/2023-04/}.
#'   CC BY 4.0.
"hambur_haque_au"

#' Beckers Australian narrative monetary policy shock
#'
#' Narrative Romer-Romer-style monetary policy shock for Australia.
#' RBA cash-rate changes are purged of their systematic response to the
#' Bank's forecasts, as in Bishop and Tulip (2017), and to credit spreads.
#' Quarterly frequency. `shock` is Beckers's credit-spread-augmented series
#' ("BT-CS"); the Bishop-Tulip series without credit spreads (`bt`) is included
#' alongside for comparison.
#'
#' @details
#' **Construction.** `bt` is the residual from a regression of the change in the
#' cash rate on its level the month before, the RBA's forecasts of underlying
#' inflation and GDP growth two quarters ahead, its estimate of the current
#' unemployment rate, and the revisions to the inflation and GDP forecasts.
#' `shock` adds three credit spreads at the end of the month before: 3-month
#' bank bills over overnight indexed swaps, the large business lending rate over
#' bank bills, and US BBB corporate bonds over 10-year Treasuries. Estimating
#' both from the paper's data file gives these two columns exactly.
#'
#' **Frequency.** This is the only quarterly series in the package, so it does
#' not need [mp_to_quarterly()].
#'
#' **One meeting per quarter.** Beckers measures the shock and the rate
#' change at one Board meeting in each quarter: March, June, September and
#' December to 1999, then February, May, August and November. Changes at
#' the quarter's other meetings are not in the series.
#'
#' **By month.** `date` is the first month of the quarter, one or two months
#' before that meeting. In a monthly panel the shock would come before the
#' decision, so move `date` to the month of the meeting first. [mp_align()]
#' shows how.
#'
#' **Licence.** The RBA puts the material on its website, where the data file
#' is, under Creative Commons Attribution 4.0 International; see
#' <https://www.rba.gov.au/copyright/>. The paper itself, from January 2020,
#' carries an older notice that asks for the Bank's consent to reproduce it.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{date}{`Date`. First day of the observation quarter.}
#'   \item{shock}{`numeric`. BT-CS shock, percentage points.}
#'   \item{bt}{`numeric`. Bishop-Tulip shock, without credit spreads,
#'     percentage points.}
#'   \item{rate_chg}{`numeric`. Cash-rate change at that one meeting,
#'     percentage points. It is not the change over the quarter: 2008 Q4 is
#'     -0.75, while the cash rate fell by 2.75 over the quarter.}
#'   \item{series}{`character`. Series identifier `"beckers_au"`.}
#' }
#'
#' @source Beckers, B. (2020). "Credit Spreads, Monetary Policy and the
#'   Price Puzzle." Reserve Bank of Australia Research
#'   Discussion Paper 2020-01. \doi{10.47688/rdp2020-01}.
#'   \url{https://www.rba.gov.au/publications/rdp/2020/2020-01/}.
#'   CC BY 4.0. Bishop-Tulip methodology: Bishop, J., & Tulip, P.
#'   (2017). "Anticipatory Monetary Policy and the Price Puzzle." RBA
#'   Research Discussion Paper 2017-02.
"beckers_au"
