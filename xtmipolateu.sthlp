{smcl}
{* *! version 2.0.0  11dec2026}{...}
{vieweralsosee "mipolate" "help mipolate"}{...}
{vieweralsosee "[D] ipolate" "help ipolate"}{...}
{vieweralsosee "" "--"}{...}
{vieweralsosee "xtarimau" "help xtarimau"}{...}
{vieweralsosee "xtetsu" "help xtetsu"}{...}
{vieweralsosee "xtrevu" "help xtrevu"}{...}
{vieweralsosee "summarizeby" "help summarizeby"}{...}
{viewerjumpto "Syntax" "xtmipolateu##syntax"}{...}
{viewerjumpto "Description" "xtmipolateu##description"}{...}
{viewerjumpto "Options" "xtmipolateu##options"}{...}
{viewerjumpto "Methods" "xtmipolateu##methods"}{...}
{viewerjumpto "Remarks" "xtmipolateu##remarks"}{...}
{viewerjumpto "Examples" "xtmipolateu##examples"}{...}
{viewerjumpto "Stored results" "xtmipolateu##results"}{...}
{viewerjumpto "Warnings and troubleshooting" "xtmipolateu##warnings"}{...}
{viewerjumpto "Limitations" "xtmipolateu##limitations"}{...}
{viewerjumpto "What's new" "xtmipolateu##whatsnew"}{...}
{viewerjumpto "References" "xtmipolateu##references"}{...}

{title:Title}

{phang}
{cmd:xtmipolateu} {hline 2} Inter- and extrapolation of the missing values
in every panel of a panel or multidimensional dataset, or in a time series,
with {helpb mipolate}, and a report document with graphs and tables

{title:Requirements}

{phang}
Stata 16 or later and {helpb mipolate} by Nicholas J. Cox
({net search mipolate:SSC}). No other packages are needed.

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
{opt i:dw}[{cmd:(}{it:#}{cmd:)}], {opt f:orward}, {opt b:ackward},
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
{opth t(varname)} names the time variable over which the values are inter-
and extrapolated. It may be any numeric variable, e.g. a date or a year; the
time points need not be equally spaced.

{dlgtab:Interpolation}

{phang}
{it:mipolate_options} are passed to {helpb mipolate}. Only one method may be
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
The statistics of {opt export()} and of the report are computed with
{helpb collapse} in every panel of the sample: {bf:N} counts the nonmissing
values of the original series and {bf:N_hat} those of the completed series,
so {bf:N_hat} = {bf:N} + {bf:filled}.

{marker remarks}{...}
{title:Remarks}

{pstd}
Which method to choose is discussed in {helpb mipolate}. In short:
{opt linear} and {opt pchip} never overshoot the observed values,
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

{pstd}
{bf:Other languages.} The same command is available for Python
({browse "https://github.com/econcz/pypanelmipolate":pypanelmipolate}), R
({browse "https://github.com/econcz/rpanelmipolate":rpanelmipolate}) and
Julia ({browse "https://github.com/econcz/PanelMipolate.jl":PanelMipolate.jl}),
with the methods of {cmd:mipolate} written anew in each language. They give
the same completed values, counts and statistics, e.g. for
{cmd:xtmipolateu calories, i(person) t(day) spline epolate}:
{break}R: {cmd:r <- panelmipolate(d, "calories", c("person", "day"),}
{cmd:method = "spline", epolate = TRUE)}
{break}Python: {cmd:r = pm.panelmipolate(d, "calories", ["person", "day"],}
{cmd:method="spline", epolate=True)}
{break}Julia: {cmd:r = panelmipolate(d, "calories", ["person", "day"];}
{cmd:method = "spline", epolate = true)}

{pstd}
They do not write reports, and they also complete the cases in which
{cmd:mipolate} stops with an error ({opt cubic} with {opt epolate}) or fills
an empty panel from another one ({opt nearest}).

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
        {cmd:. xtmipolateu calories, nearest export(delimited out.csv, replace)}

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
{c -} {it:varname: mipolate failed} (any code): an invalid
{it:mipolate_option}, e.g. two methods or {opt ties()} without
{opt nearest}; use {opt onerror(warn)} to continue.{p_end}
{phang}
{c -} {it:put() must be docx or pdf} (r(198)) and
{it:nformat() must be a numeric format} (r(120)).{p_end}

{marker limitations}{...}
{title:Limitations}

{phang}
{c -} {bf:Repeated time values.} {cmd:mipolate} averages the values of a
panel at the same time point; in panel data, each time point should appear
once per panel.{p_end}
{phang}
{c -} {bf:Large reports.} One graph is drawn per variable with one plot per
panel; with many panels, use {it:if} or several calls.{p_end}

{marker whatsnew}{...}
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
Julia ({bf:PanelMipolate.jl}) with the same results.{p_end}

{title:Author}

{pstd}
{bf:Ilya Bolotov}
{break}Prague University of Economics and Business
{break}Prague, Czech Republic
{break}{browse "mailto:ilya.bolotov@vse.cz":ilya.bolotov@vse.cz}

{pstd}
Version 2.0.0 was prepared with the assistance of Claude (Anthropic), an AI
assistant.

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
