{smcl}
{* *! version 2.0.2  13dec2026}{...}
{vieweralsosee "mipolate" "help mipolate"}{...}
{vieweralsosee "[D] ipolate" "help ipolate"}{...}
{vieweralsosee "" "--"}{...}
{vieweralsosee "xtarimau" "help xtarimau"}{...}
{vieweralsosee "xtetsu" "help xtetsu"}{...}
{vieweralsosee "xtrevu" "help xtrevu"}{...}
{vieweralsosee "summarizeby" "help summarizeby"}{...}
{viewerjumpto "Syntax" "xtmipolateu##syntax"}{...}
{viewerjumpto "Description" "xtmipolateu##description"}{...}
{viewerjumpto "Quick start" "xtmipolateu##quick"}{...}
{viewerjumpto "Options" "xtmipolateu##options"}{...}
{viewerjumpto "Methods" "xtmipolateu##methods"}{...}
{viewerjumpto "Remarks" "xtmipolateu##remarks"}{...}
{viewerjumpto "Other languages" "xtmipolateu##ports"}{...}
{viewerjumpto "Examples" "xtmipolateu##examples"}{...}
{viewerjumpto "Stored results" "xtmipolateu##results"}{...}
{viewerjumpto "Warnings and troubleshooting" "xtmipolateu##warnings"}{...}
{viewerjumpto "Limitations" "xtmipolateu##limitations"}{...}
{viewerjumpto "What's new" "xtmipolateu##whatsnew"}{...}
{viewerjumpto "References" "xtmipolateu##references"}{...}

{title:Title}

{phang}
{cmd:xtmipolateu} {hline 2} Interpolate and extrapolate missing values in
time series and multidimensional panels and report the results

{title:Requirements}

{phang}
Stata 16 or later and {helpb mipolate} by Nicholas J. Cox
({net search mipolate:SSC}). No other packages are needed.

{pstd}
To install version 2.0.2 from the command line in a conda environment, use
{cmd:conda install -c ilyabolotov stata-xtmipolateu=2.0.2}. Start Stata
from the activated environment and enter

        {cmd:. local p : environment CONDA_PREFIX}
        {cmd:. adopath ++ "`p'/share/stata/ado"}
        {cmd:. which xtmipolateu}
        {cmd:. which mipolate}

{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmd:xtmipolateu} {varlist} {ifin} [{cmd:,} {it:options}]

{p 8 17 2}
{cmd:xtmipolateu}{space 2}(to replay the last results)

{synoptset 32 tabbed}{...}
{synopthdr}
{synoptline}
{syntab:Panels and time}
{synopt :{opth i(varlist)}}the panel variable(s); default: the panel
variable of {helpb tsset} when {opt t()} is omitted{p_end}
{synopt :{opth t(varname)}}the time variable; default: the time variable of
{helpb tsset}{p_end}

{syntab:Interpolation}
{synopt :{it:mipolate_options}}the method and options of {helpb mipolate}:
{opt l:inear} (default), {opt c:ubic}, {opt s:pline}, {opt p:chip},
{opt idw}, {opt idw2(#)}, {opt f:orward}, {opt b:ackward},
{opt n:earest} [{opt ties()}], {opt g:roupwise} and {opt e:polate}{p_end}
{synopt :{opt gen:erate(prefix)}}save the completed series as
{it:prefix}{it:varname}; default: replace the missing values in place{p_end}
{synopt :{opt flag(prefix)}}mark the filled values in {it:prefix}{it:varname}
(1 filled, 0 not){p_end}
{synopt :{opt on:error(stop|warn|skip)}}what to do when {cmd:mipolate} fails
for a variable; default {cmd:stop}{p_end}
{synopt :{opt trace}}show the output of {cmd:mipolate}{p_end}

{syntab:Export}
{synopt :{opt export(...)}}export the statistics of the original and the
completed series with {helpb export} ({it:everything} after {cmd:export}){p_end}

{syntab:Report}
{synopt :{opt put(docx|pdf)}}write a report with {helpb putdocx} or
{helpb putpdf}{p_end}
{synopt :{opt ti:tle(string)}}the title of the report{p_end}
{synopt :{opt pbr:eak}}a page break between the graph and the table{p_end}
{synopt :{opth nfor:mat(%fmt)}}the format of the statistics in the tables;
default {cmd:%9.2fc}{p_end}
{synopt :{opt sa:ving(filename[, ...])}}save the report with
{cmd:putdocx save} or {cmd:putpdf save}{p_end}
{synoptline}
{p2colreset}{...}
{p 4 6 2}
{cmd:by} and weights are not allowed. {it:varlist} may contain wildcards.
{p_end}

{marker description}{...}
{title:Description}

{pstd}
{cmd:xtmipolateu} fills the missing values of the variables in {it:varlist}
in every panel by inter- or extrapolation over the time variable with
{helpb mipolate} (Cox 2015), which offers more methods than {helpb ipolate}:
linear, cubic, spline, piecewise cubic Hermite (pchip), inverse distance
weighting, forward and backward filling, nearest neighbor and groupwise
filling, with or without extrapolation. It is the sister program of
{helpb xtarimau}, {helpb xtetsu} and {helpb xtrevu}, which estimate a model
in every panel of a heterogeneous panel.

{pstd}
The panels are the groups of {opt i()}: one variable for panel data, several
variables for multidimensional data (e.g. country and product) or none for a
single time series. When {opt t()} is omitted, the panel and time variables
of {helpb tsset} or {helpb xtset} are used.

{pstd}
For every variable, {cmd:xtmipolateu} reports and returns the numbers of
observations, of missing values, of filled values and of values that remain
missing, overall and in every panel. Optionally, it saves the completed
series under a prefix instead of replacing the missing values, marks the
filled values, exports the descriptive statistics of the original and the
completed series and writes a report document with a graph and a table for
every variable.

{marker quick}{...}
{title:Quick start}

{pstd}
Two panels have observations at times 1 and 3. Estimate the missing value
at time 2 in each panel. Use {opt generate()} to keep the original series
and {opt flag()} to identify the two estimates.

        {cmd:. clear}
        {cmd:. set obs 6}
        {cmd:. generate byte id = ceil(_n / 3)}
        {cmd:. generate byte t = mod(_n - 1, 3) + 1}
        {cmd:. generate double y = 10 * id + t if t != 2}
        {cmd:. xtmipolateu y, i(id) t(t) generate(c_) flag(f_)}
        {cmd:. matrix list r(summary)}
        {cmd:. list id t y c_y f_y, sepby(id)}
        {cmd:. assert c_y == 10 * id + t}
        {cmd:. assert f_y == (t == 2)}

{pstd}
The first panel gives 12 and the second 22. In {cmd:r(summary)}, {bf:N}
is 6, {bf:missing} and {bf:filled} are both 2, {bf:remaining} is 0,
{bf:share} is 1, and {bf:rc} is 0. See
{help xtmipolateu##results:Stored results} for the panel counts.

{marker options}{...}
{title:Options}

{dlgtab:Panels and time}

{phang}
{opth i(varlist)} names the variables that define the panels. The panels
are formed with {cmd:egen group(), missing}, so missing values of
{opt i()} form panels of their own. With {opt i()} omitted and {opt t()}
specified, the data are one time series (as in version 1). With both
omitted, the settings of {helpb tsset} are used.

{phang}
{opth t(varname)} names the numeric time variable, e.g., a date or a year.
The time points need not be equally spaced. Store {cmd:%tc} clock readings
as {cmd:double} to retain millisecond resolution.

{dlgtab:Interpolation}

{phang}
{it:mipolate_options} select the method of {helpb mipolate}. Only one may be
specified; the default is {opt linear}. {opt epolate} adds extrapolation
before the first and after the last nonmissing value of a panel for the
methods that support it. The option {opt generate()} of {cmd:mipolate} is
handled by {cmd:xtmipolateu} (see below).

{phang}
{opt generate(prefix)} saves the completed series of each variable as
{it:prefix}{it:varname} and keeps the variable itself unchanged. By default,
the missing values are replaced in place, as in version 1.

{phang}
{opt flag(prefix)} creates {it:prefix}{it:varname} = 1 for the values filled
by {cmd:mipolate} and 0 for the others (missing outside the sample).

{phang}
{opt onerror(stop|warn|skip)} decides what happens when {cmd:mipolate} fails
for a variable (e.g. with an invalid option): {cmd:stop} (default) stops with
its return code, {cmd:warn} displays a warning and continues, {cmd:skip}
continues silently. The return code is stored in the column {bf:rc} of
{cmd:r(summary)}.

{phang}
{opt trace} shows the output of {cmd:mipolate} instead of a dot per
variable.

{dlgtab:Export}

{phang}
{opt export(...)} exports the statistics of the original and the completed
series with {helpb export}, e.g. {cmd:export(delimited using stats.csv,}
{cmd:replace)} or {cmd:export(excel using stats.xlsx, firstrow(variables)}
{cmd:replace)}. The data set has one row per variable and panel and the
variables {bf:variable}, the variables of {opt i()}, {bf:N mean sd min max}
of the original series, {bf:N_hat mean_hat sd_hat min_hat max_hat} of the
completed series and {bf:filled}, the number of filled values. The data in
memory are not changed.

{dlgtab:Report}

{phang}
{opt put(docx|pdf)} writes a report with {helpb putdocx} or {helpb putpdf}:
a title, a sentence on the method, a summary table with one row per variable
and, for every variable, a graph and a table. The graph shows the completed
series as a line and the filled values as circles, one plot per panel. The
table holds the statistics of {opt export()} for every panel. If a document
is already open (e.g. after {cmd:putdocx begin, landscape}), the report is
appended to it; otherwise a new one is begun. Each table is named after its
variable, and the summary table {bf:xtmipolateu_summary}, so they can be
restyled with {helpb putdocx table} or {helpb putpdf table} afterwards. The
graphs use the current scheme.

{phang}
{opt title(string)} sets the title of the report; default "Interpolation and
extrapolation of missing values".

{phang}
{opt pbreak} adds a page break between the graph and the table of every
variable. Every variable begins on a new page.

{phang}
{opth nformat(%fmt)} sets the format of the means, standard deviations,
minima and maxima in the tables; the counts use {cmd:%12.0fc}.

{phang}
{opt saving(filename[, ...])} saves the report with {cmd:putdocx save} or
{cmd:putpdf save} and closes it. Without it, the document stays open for more
content and must be saved by the user.

{marker methods}{...}
{title:Methods}

{pstd}
The sample is marked by {it:if}, {it:in} and nonmissing {opt t()}. The
panels of the sample are numbered with {cmd:egen group(}{it:i}{cmd:), missing}
and passed to {cmd:mipolate} as its option {opt by()}, so every panel is
filled from its own values only, and {it:in} refers to the observation
numbers of the whole data set. For every variable, {cmd:mipolate} computes a
completed series; the values that were missing in the sample and are
nonmissing in it are the filled values. They replace the missing values (or
are saved under {opt generate()}); the observed values are never changed.

{pstd}
{opt pchip} and {opt idw} are computed by {cmd:xtmipolateu} itself, with the
formulas of {cmd:mipolate}: in every panel, the mean of the nonmissing
values of each time point is interpolated where it is missing ({opt pchip}:
if the panel has at least three time points with values). The results are
those of {cmd:mipolate}, which stops with an error in panels with no or one
missing value ({opt pchip}) or with one time point ({opt idw}).

{pstd}
For the following rules, use the distinct times in the selected sample
of one panel. If several observations share a time, their nonmissing
values are averaged for interpolation. An existing value is retained even
when it differs from this mean. A missing time variable excludes the row;
a missing response at a known time is a candidate for interpolation.

{phang}
{bf:Linear.} Let a and b be the closest observed times on either side of
t. The estimate is y(a) + (t - a) [y(b) - y(a)] / (b - a). For example,
at t = 2 between (1, 10) and (5, 30) this gives 15, not 20. The distances
are measured in units of {opt t()}, not in rows.{p_end}

{phang}
{bf:Cubic.} The Lagrange polynomial passes through the two nearest
observed points on each side. Without two on each side, the cubic step
leaves the value missing.{p_end}

{phang}
{bf:Spline.} A natural cubic spline passes through the observed points
and has zero second derivative at each end. In {cmd:mipolate} 1.2.0 the
spline step requires more than one distinct time with a missing value.
For a single interior gap, consider {opt linear} or {opt pchip}.{p_end}

{phang}
{bf:Pchip.} The piecewise cubic Hermite interpolant preserves the shape
of monotone data between observations. It uses at least three observed
times. The end polynomials extend beyond the observed range and can turn
sharply there, even when the data are monotone.{p_end}

{phang}
{bf:Inverse distance weighting.} {opt idw2(#)} takes a weighted mean of
all observed values in the panel. The weight at time s is proportional
to 1 / |t - s|^p. The power p must be nonnegative; {opt idw} sets p = 2.
At p = 0 each observed time has the same weight. An observed mean at
the requested time takes precedence over weighting.{p_end}

{phang}
{bf:Forward and backward.} {opt forward} carries the last observed value
forward. Leading gaps remain missing. {opt backward} carries the next
observed value backward and leaves trailing gaps missing.{p_end}

{phang}
{bf:Nearest.} The nearest observed time supplies the value. At a midpoint
the default is the mean of the two values. {cmd:ties(before)} and
{cmd:ties(after)} select by time; {cmd:ties(min)} and {cmd:ties(max)}
select by value. For 30, missing, 10 at equally spaced times, the default
gives 20, {cmd:ties(before)} gives 30 and {cmd:ties(min)} gives 10.{p_end}

{phang}
{bf:Groupwise.} Use this method for a characteristic that is constant
within a panel. Conflicting nonmissing values give r(498). To process
other variables despite a conflict, specify {cmd:onerror(warn)} and
check the last column of {cmd:r(summary)}.{p_end}

{pstd}
{opt epolate} extends the line through the first two consecutive completed
values to the left and the last two to the right. With {opt spline}, this
is a linear extension of the completed series. It does not evaluate the
last cubic segment outside the observed interval.

{pstd}
The statistics of {opt export()} and of the report are computed with
{helpb collapse} in every panel of the sample: {bf:N} counts the nonmissing
values of the original series and {bf:N_hat} those of the completed series,
so {bf:N_hat} = {bf:N} + {bf:filled}.

{marker remarks}{...}
{title:Remarks}

{pstd}
Which method to choose is discussed in {helpb mipolate}. In short:
{opt linear} and {opt pchip} preserve the range between neighboring points,
{opt spline} and {opt cubic} give smooth curves that may overshoot,
{opt forward}, {opt backward} and {opt nearest} carry observed values over,
and {opt groupwise} fills a value only when all nonmissing values of the
panel are equal. Extrapolation ({opt epolate}) far from the observed values
should be used with care.

{pstd}
Values that remain missing (column {bf:remaining} of {cmd:r(summary)}) are
those that the method cannot fill, e.g. before the first and after the last
observed value without {opt epolate}, or in panels without any observed
value.

{marker ports}{...}
{title:Other languages}

{pstd}
Version 2.0.2 is also available for Python
({browse "https://github.com/econcz/pypanelmipolate":pypanelmipolate}), R
({browse "https://github.com/econcz/rpanelmipolate":rpanelmipolate}) and
Julia ({browse "https://github.com/econcz/PanelMipolate.jl":PanelMipolate.jl}),
with the methods of {cmd:mipolate} written anew in each language.
For example, the following calls correspond to
{cmd:xtmipolateu calories, i(person) t(day) spline epolate}:
{break}R: {cmd:r <- panelmipolate(d, "calories", c("person", "day"),}
{cmd:method = "spline", epolate = TRUE)}
{break}Python: {cmd:r = pm.panelmipolate(d, "calories", ["person", "day"],}
{cmd:method="spline", epolate=True)}
{break}Julia: {cmd:r = panelmipolate(d, "calories", ["person", "day"];}
{cmd:method = "spline", epolate = true)}

{pstd}
The ports return a completed copy, counts and statistics. Use
{opt generate()} in Stata to keep the original series. Only the Stata
command writes reports. With {opt cubic} and {opt epolate}, the ports can
return a result when {cmd:mipolate} 1.2.0 fails with r(110). For
{opt nearest}, a panel with no observations stays empty in the reference
tests. Neither {opt pchip} nor {opt idw} requires a workaround in
{cmd:xtmipolateu} 2.0.2.

{pstd}
For comparable panel tables, use the same type of identifier. Stata
orders the empty string first and numeric missing values last. The ports
distinguish a missing text identifier from the empty string and place
missing identifiers last. Compare labeled numeric identifiers with their
codes, not their displayed labels.

{pstd}
Stata clock readings have no time zone. The Python and R panel functions
use local clock readings; Julia's DateTime also has no zone. Convert all
times to UTC first to measure elapsed time across daylight saving time
changes. Two occurrences of the same local time otherwise coincide.

{marker examples}{...}
{title:Examples}

{pstd}
Setup: three persons observed daily, with about a quarter of the values
missing.

        {cmd:. sysuse xtline1, clear}
        {cmd:. replace calories = . if ! mod(_n, 5) | ! mod(_n, 14)}
        {cmd:. preserve}

{pstd}
Every example starts from these data, restored with
{cmd:restore, preserve}, because the examples without {cmd:generate()}
complete {cmd:calories} in place. The data are {cmd:xtset} by {cmd:person}
and {cmd:day}, so {opt i()} and {opt t()} can be omitted; they are given
where they differ or for clarity.

{pstd}
Example 1: linear interpolation in every panel; the panels and time from
{cmd:xtset}.

        {cmd:. xtmipolateu calories}
        * 282 values were missing, 278 filled, 4 remain (at the ends)

{pstd}
Example 2: splines with extrapolation, keeping the original variable and
marking the filled values.

        {cmd:. restore, preserve}
        {cmd:. xtmipolateu calories, spline epolate gen(c_) flag(f_)}
        {cmd:. matrix list r(filled)}
        {cmd:. tabulate f_calories}

{pstd}
Example 3: the statistics of the original and the completed series.

        {cmd:. restore, preserve}
        {cmd:. xtmipolateu calories, n export(delimited using out.csv, replace)}

{pstd}
Example 4: a Word report.

        {cmd:. restore, preserve}
        {cmd:. xtmipolateu calories, spline epolate put(docx)}
        {cmd:. putdocx save report.docx, replace}

{pstd}
Example 5: a PDF report in landscape, with a custom title and scheme.

        {cmd:. restore, preserve}
        {cmd:. set scheme s1color}
        {cmd:. putpdf begin, landscape}
        {cmd:. xtmipolateu calories, epolate put(pdf) pbreak title("Calories")}
        {cmd:. putpdf save report.pdf, replace}

{pstd}
Example 6: multidimensional data, with the panels formed by two variables.

        {cmd:. restore, preserve}
        {cmd:. generate byte half = day > td(30jun2002)}
        {cmd:. xtmipolateu calories, i(person half) t(day) pchip}

{pstd}
Example 7: complete only the first half of the year; the other days are
neither used nor changed.

        {cmd:. restore, preserve}
        {cmd:. xtmipolateu calories if day <= td(30jun2002), i(person) t(day)}
        * 139 values were missing, 137 filled, 2 remain
        {cmd:. count if missing(calories) & day > td(30jun2002)}
        * 143 values in the second half are still missing

{pstd}
Example 8: inverse distance weights to the power of 3, and the nearest
value with ties resolved by the later one (all 282 values are filled).

        {cmd:. restore, preserve}
        {cmd:. xtmipolateu calories, idw2(3) gen(w_)}
        {cmd:. xtmipolateu calories, nearest ties(after) gen(n_)}

{pstd}
Example 9: a method that fails; with {cmd:onerror(warn)}, the variable is
left as it is and the return code is reported.

        {cmd:. restore, preserve}
        {cmd:. xtmipolateu calories, i(person) t(day) groupwise onerror(warn)}
        * warning: calories: mipolate failed with r(498)
        {cmd:. matrix list r(summary)}

{pstd}
Example 10: replay the last results.

        {cmd:. xtmipolateu}

        {cmd:. restore}

{pstd}
Example 11: a midpoint on the local clock in Prague on March 29, 2020.
The three clock readings are 00:30, 03:30 and 06:30. The default rule
averages 10 and 30. The later value is selected with {cmd:ties(after)}.

        {cmd:. clear}
        {cmd:. set obs 3}
        {cmd:. generate double t = tc(29mar2020 00:30:00) + (_n-1)*10800000}
        {cmd:. format t %tc}
        {cmd:. generate y = 10 * _n if _n != 2}
        {cmd:. xtmipolateu y, t(t) nearest generate(c_)}
        {cmd:. xtmipolateu y, t(t) nearest ties(after) generate(a_)}
        {cmd:. assert c_y[2] == 20 & a_y[2] == 30}

{pstd}
Example 12: express time as an offset from the first observation. For
second or millisecond data this reduces loss of precision in extrapolation.

        {cmd:. generate double seconds = (t - t[1]) / 1000}
        {cmd:. xtmipolateu y, t(seconds) linear epolate generate(l_)}
        {cmd:. assert l_y[2] == 20}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:xtmipolateu} stores the following in {cmd:r()}:

{synoptset 23 tabbed}{...}
{p2col 5 23 26 2: Scalars}{p_end}
{synopt:{cmd:r(N_groups)}}number of panels in the sample{p_end}

{p2col 5 23 26 2: Macros}{p_end}
{synopt:{cmd:r(method)}}method of {cmd:mipolate}
(e.g. {bf:spline epolate}){p_end}
{synopt:{cmd:r(varlist)}}the variables filled{p_end}
{synopt:{cmd:r(panelvar)}}the variables of the panels (empty for one
series){p_end}
{synopt:{cmd:r(timevar)}}the time variable{p_end}

{p2col 5 23 26 2: Matrices}{p_end}
{synopt:{cmd:r(summary)}}one row per variable: {bf:N} (observations in the
sample), {bf:missing}, {bf:filled}, {bf:remaining}, {bf:share} (filled /
missing) and the return code {bf:rc} of {cmd:mipolate}{p_end}
{synopt:{cmd:r(missing)}}missing values, one row per panel and one column
per variable{p_end}
{synopt:{cmd:r(filled)}}filled values, one row per panel and one column per
variable{p_end}
{p2colreset}{...}

{pstd}
The rows of {cmd:r(missing)} and {cmd:r(filled)} are named after the panel
values when {opt i()} is one numeric variable with integer values, and are
numbered in the order of {cmd:egen group()} otherwise.

{marker warnings}{...}
{title:Warnings and troubleshooting}

{phang}
{c -} {it:mipolate not found} (r(499)): {cmd:ssc install mipolate}.{p_end}
{phang}
{c -} {it:option t() required} (r(198)): specify {opt t()} or {cmd:tsset}
the data.{p_end}
{phang}
{c -} {it:the variables to fill may not be in t() or i()} (r(198)).{p_end}
{phang}
{c -} {it:variable ... already defined} (r(110)): a variable of
{opt generate()} or {opt flag()} exists.{p_end}
{phang}
{c -} {it:mipolate failed with r(110)} with {cmd:cubic epolate}: the
dependency can reuse a temporary name. Try {cmd:linear epolate} if a
linear fit is suitable, or omit extrapolation.{p_end}
{phang}
{c -} {it:no observations} (r(2000)): check {it:if}, {it:in} and
missing times. An empty sample differs from a nonempty panel in which
every response is missing.{p_end}
{phang}
{c -} {it:varname: mipolate failed} (any code): an invalid
{it:mipolate_option}, e.g. two methods or {opt ties()} without
{opt nearest}; use {opt onerror(warn)} to continue.{p_end}
{phang}
{c -} {it:put() must be docx or pdf} (r(198)) and
{it:nformat() must be a numeric format} (r(120)).{p_end}

{marker limitations}{...}
{title:Limitations}

{phang}
{c -} {bf:Precision.} With closely spaced observations on a large
absolute clock axis, {cmd:spline epolate} may lose significant digits at
the endpoints. Subtract a nearby origin in double precision before
estimating. See {help xtmipolateu##examples:Example 12}.{p_end}
{phang}
{c -} {bf:Storage.} Generated copies start with the original storage
type. To retain double precision in either the original or the copy,
use {cmd:recast double} before interpolation.{p_end}
{phang}
{c -} {bf:Repeated time values.} {cmd:mipolate} averages the values of a
panel at the same time point; in panel data, each time point should appear
once per panel.{p_end}
{phang}
{c -} {bf:Large reports.} One graph is drawn per variable with one plot per
panel; with many panels, use {it:if} or several calls.{p_end}

{marker whatsnew}{...}
{title:What's new in version 2.0.2}

{pstd}
The help now explains the nine methods, clock times, panel ordering and
precision at short intervals. The certification file checks midpoints,
empty panels and missing times. The interpolation rules are unchanged.

{title:What's new in version 2.0.0}

{p 8 10 2}
- the panels and time are taken from {cmd:tsset} when {opt t()} is
omitted; calls of version 1 work as before;{p_end}
{p 8 10 2}
- {it:in} no longer gives r(190), and {it:if} and {it:in} also restrict the
statistics;{p_end}
{p 8 10 2}
- new options {opt generate()}, {opt flag()}, {opt onerror()}, {opt trace}
and {opt title()};{p_end}
{p 8 10 2}
- a summary table and the stored results {cmd:r(summary)}, {cmd:r(missing)},
{cmd:r(filled)}, {cmd:r(method)}, {cmd:r(varlist)}, {cmd:r(panelvar)} and
{cmd:r(timevar)}; replay;{p_end}
{p 8 10 2}
- the report: a summary table, graphs of the completed series with the filled
values marked (instead of normalized series) and tables with the statistics
by panel; {opt export()} works with {cmd:set varabbrev off};{p_end}
{p 8 10 2}
- the statistics are computed with {helpb collapse}; {helpb summarizeby} is
no longer required;{p_end}
{p 8 10 2}
- {opt pchip} and {opt idw} no longer stop with an error in panels that
have no or one missing value or one time point;{p_end}
{p 8 10 2}
- versions for Python ({bf:pypanelmipolate}), R ({bf:rpanelmipolate}) and
Julia ({bf:PanelMipolate.jl}).{p_end}

{title:Author}

{pstd}
{bf:Ilya Bolotov}
{break}Prague University of Economics and Business
{break}Prague, Czech Republic
{break}{browse "mailto:ilya.bolotov@vse.cz":ilya.bolotov@vse.cz}

{pstd}
Version 2.0.0 was prepared with the assistance of Claude (Anthropic), an AI
assistant. OpenAI's ChatGPT assisted with the tests and documentation
for version 2.0.2.

{pstd}
    Thanks for citing this software and my works on the topic:

{p 8 8 2}
    Bolotov, I. (2020). XTMIPOLATEU: Stata module to replace missing values
    in a time series, two- or multidimensional varlist with interpolated
    (extrapolated) ones. Available from
    {browse "https://ideas.repec.org/c/boc/bocode/s458881.html"}.{p_end}

{marker references}{...}
{title:References}

{phang}
Cox, N. J. 2015. MIPOLATE: Stata module to interpolate values. Statistical
Software Components, Boston College Department of Economics.
{p_end}
