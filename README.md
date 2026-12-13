# xtmipolateu — Interpolate and Extrapolate Missing Values in Panels

**xtmipolateu 2.0.2** fills missing observations along a time variable, separately for each panel and each variable. It uses Nicholas J. Cox's `mipolate`, keeps observed values, and reports what it filled and what remains missing. You can save the estimates and their flags, export descriptive statistics, or add tables and graphs to a Word or PDF report.

## Contents

- [Installation](#installation)
- [Quick Start](#quick-start)
- [How It Works](#how-it-works)
- [Examples](#examples)
- [User Reference](#user-reference)
- [Troubleshooting and Limitations](#troubleshooting-and-limitations)
- [Correspondence with Python, R, and Julia](#correspondence-with-python-r-and-julia)
- [What's New in 2.0.2](#whats-new-in-202)
- [Citing and License](#citing-and-license)

## Installation

Use Stata 16 or later. Install `mipolate` from SSC with `ssc install mipolate` if `which mipolate` cannot find it. Download the [release](https://github.com/econcz/stata-xtmipolateu/releases/tag/v2.0.2) and put `xtmipolateu.ado` and `xtmipolateu.sthlp` together on your `adopath`. Alternatively, in an activated conda environment, run:

```bash
conda install -c ilyabolotov stata-xtmipolateu=2.0.2
```

Start Stata from that environment and enter:

```stata
local p : environment CONDA_PREFIX
adopath ++ "`p'/share/stata/ado"
which xtmipolateu
which mipolate
help xtmipolateu
```

Check that `which` lists the intended files. The [help file](xtmipolateu.sthlp) includes the complete syntax, method definitions, 12 examples, stored results, and report options.

## Quick Start

In a new session, create two panels with a gap at time 2. Keep the original `y` and save a completed copy and an indicator.

```stata
clear
set obs 6
generate byte id = ceil(_n / 3)
generate byte t = mod(_n - 1, 3) + 1
generate double y = 10 * id + t if t != 2
xtmipolateu y, i(id) t(t) generate(c_) flag(f_)
matrix list r(summary)
matrix list r(filled)
assert c_y == 10 * id + t
assert f_y == (t == 2)
```

The two estimates are 12 and 22. Of six rows, two were missing, both were filled, and none remain missing. Each panel contributes one fill.

## How It Works

`i()` identifies panels; supply several variables for a composite key. `t()` sets the coordinate. With `t()` alone there is one series. Omit both to use the current `tsset` declaration. Time gaps need not be regular. Rows outside `if` or `in` and rows without a time do not contribute. A missing panel ID can identify a panel.

At a repeated time, observed values supply their mean for interpolation. Only gaps are filled. A time with no row is not a missing value: create the row first if you need an estimate there.

| Method | Rule |
|---|---|
| `linear` (default) | Join the observations on either side by a straight line. |
| `cubic` | Fit a cubic through two observed times on each side. |
| `spline` | Fit a natural cubic spline within the observed range; the underlying command requires more than one missing time. |
| `pchip` | Use shape-preserving Hermite polynomials with at least three observed times. |
| `idw`, `idw2(#)` | Weight observations by inverse distance raised to a power (default 2). |
| `forward`, `backward` | Carry the preceding or following value into the gap. |
| `nearest` | Use the closest value. For a tie, take the mean unless `ties(before)`, `ties(after)`, `ties(min)`, or `ties(max)` is specified. |
| `groupwise` | Fill from the single distinct observed value in each panel. |

`epolate` extends linear, cubic, and spline results using the slope of the first or last two consecutive completed points. Inspect long extrapolations before using them.

## Examples

### 1. A clock-time midpoint

```stata
clear
set obs 3
generate double t = tc(29mar2020 00:30:00) + (_n - 1) * 10800000
format t %tc
generate double y = 10 * _n if _n != 2
xtmipolateu y, t(t) nearest generate(c_)
xtmipolateu y, t(t) nearest ties(after) generate(a_)
assert c_y[2] == 20 & a_y[2] == 30
```

Stata compares the displayed clock readings 00:30, 03:30, and 06:30. `%tc` carries no time zone. Convert instants to UTC first to measure elapsed time across a daylight-saving change.

### 2. Daily series, separate panels, and a sample restriction

```stata
sysuse xtline1, clear
replace calories = . if !mod(_n, 5) | !mod(_n, 14)
generate byte half = day > td(30jun2002)
xtmipolateu calories, i(person half) t(day) pchip gen(p_) flag(f_)
matrix list r(missing)
xtmipolateu calories if !half, i(person) t(day) idw2(3) gen(w_)
assert missing(w_calories) if half & missing(calories)
```

The first call treats each person's two half-years separately. The second uses only the first half-year. Neither changes `calories`.

### 3. Export and review

With the data from Example 2, run the following in a writable directory. `replace` overwrites `stats.csv`.

```stata
xtmipolateu calories, i(person) t(day) spline epolate generate(s_) ///
    export(delimited using stats.csv, replace)
matrix list r(summary)
confirm file stats.csv
```

The file compares the original and completed series by panel. For document output, see Examples 4 and 5 in `help xtmipolateu`.

## User Reference

`xtmipolateu varlist [if] [in], i(panelvars) t(timevar) [method options]`

- Without `generate(prefix)`, the command replaces missing values in place. `flag(prefix)` records 1 for a fill, 0 otherwise, and missing outside the sample.
- `onerror(stop)` stops on the first failure. `warn` and `skip` continue; inspect `rc` for each variable. Use `trace` to see the underlying command's output.
- `r(summary)` contains `N`, `missing`, `filled`, `remaining`, `share`, and `rc`. The share is the fraction of initial gaps filled. `r(missing)` and `r(filled)` give panel counts; `r(N_groups)` gives the panel count.
- Save `r()` results before the next r-class command. Type `xtmipolateu` without arguments to replay the last available results.

## Troubleshooting and Limitations

- `r(498)` with `groupwise` means at least one group contains conflicting observed values. Check the key and the intended method.
- `mipolate` 1.2.0 can fail with `r(110)` for `cubic epolate`. Examine the return code before using results. The ports can complete that combination.
- Use `double` for clock values. On fine grids, spline extrapolation can lose significant digits when the clock origin is far away. Subtract a nearby origin first, for example `generate double seconds = (t - t[1]) / 1000` when the first row has a valid clock reading.
- Run `do xtmipolateu_certification.do` from the source directory in a fresh session with this version on the `adopath`. The certification checks 56 cases.

## Correspondence with Python, R, and Julia

[pypanelmipolate](https://github.com/econcz/pypanelmipolate), [rpanelmipolate](https://github.com/econcz/rpanelmipolate), and [PanelMipolate.jl](https://github.com/econcz/PanelMipolate.jl) 2.0.2 return a completed copy, counts, and statistics. The Stata command also writes reports. For comparable panel order, use the same ID representation: Stata sorts the empty string first and numeric missing values last. The ports distinguish a text null from an empty string.

## What's New in 2.0.2

The help file explains time scales, ties, repeated observations, export, and numerical precision. The certification now checks clock midpoints and returns a failing exit status when a check fails. The estimation rules are those of 2.0.0.

## Citing and License

Bolotov, I. (2020). [XTMIPOLATEU: Stata module to replace missing values in a time series, two- or multidimensional varlist with interpolated (extrapolated) ones](https://ideas.repec.org/c/boc/bocode/s458881.html). Software version 2.0.2.

Cox, N. J. (2015). *MIPOLATE: Stata module to interpolate values*. Statistical Software Components, Boston College Department of Economics.

Released under the [MIT License](LICENSE). See the help file for acknowledgments.
