* CERTIFICATION FILE for xtmipolateu 2.0.2
* Run in an empty folder with an empty profile.do. Optionally, set the
* global XTM to the directory containing the ado-file under test.
version 16.0
clear all
set more off
if "$XTM" != "" adopath ++ "$XTM"
which xtmipolateu
which mipolate

cap program drop chk
program define chk
	args name cond
	cap assert `cond'
	local rc = _rc
	di as txt "T|`name'|" cond(`rc', "FAIL", "ok")
	if `rc' exit `rc'
end

tempfile base
sysuse xtline1, clear
replace calories = . if ! mod(_n, 5) | ! mod(_n, 14)
g double kcal = calories / 1000
save `base'
* 1. the result equals mipolate with by()
foreach m in "" spline pchip "nearest" "forward" "spline epolate" {
	use `base', clear
	qui mipolate calories day, by(person) gen(ref) `m'
	replace ref = calories if ! mi(calories)
	xtmipolateu calories, i(person) t(day) `m'
	local key = subinstr("`m'", " ", "_", .)
	chk ref_`key' "calories == float(ref) | (mi(calories) & mi(ref))"
	chk method_`key' `"r(method) == cond("`m'" == "", "linear", "`m'")"'
}
* 2. counts per panel and in total
use `base', clear
xtmipolateu calories kcal, i(person) t(day) epolate
mat M = r(missing)
mat F = r(filled)
mat S = r(summary)
chk rows "rowsof(M) == 3 & colsof(M) == 2 & r(N_groups) == 3"
loc cn : colnames M
loc rn : rownames S
chk names `"`"`cn'"' == "calories kcal" & `"`rn'"' == "calories kcal""'
chk miss "M[1,1] + M[2,1] + M[3,1] == 282 & S[1,2] == 282"
chk fill "F[1,1] + F[2,1] + F[3,1] == S[1,3] & S[1,4] == 0 & S[1,6] == 0"
chk nomiss "! mi(calories, kcal)"
chk locals `"r(panelvar) == "person" & r(timevar) == "day""'
* 3. replay
xtmipolateu
chk replay `"rowsof(r(summary)) == 2 & r(method) == "linear epolate""'
* 4. generate() and flag(): the original variable is kept
use `base', clear
xtmipolateu calories, i(person) t(day) gen(c_) flag(f_)
qui count if mi(calories)
chk gen_orig "r(N) == 282"
chk gen_vals "c_calories == calories if ! mi(calories)"
chk flag "f_calories == (mi(calories) & ! mi(c_calories))"
cap xtmipolateu calories, i(person) t(day) gen(c_)
chk gen_exists "_rc == 110"
cap xtmipolateu calories, i(person) t(day) gen(a b)
chk gen_badname "_rc == 198"
* 5. if and in: only the sample changes (in no longer gives r(190))
use `base', clear
g double c0 = calories
xtmipolateu calories in 1/100, i(person) t(day)
chk in_rest "calories == c0 | (mi(calories) & mi(c0)) in 101/l"
qui count if mi(calories) in 1/100
chk in_sample "r(N) <= 1"
use `base', clear
g double c0 = calories
xtmipolateu calories if person == 2, i(person) t(day)
chk if_rest "calories == c0 | (mi(calories) & mi(c0)) if person != 2"
chk if_groups "r(N_groups) == 1"
* 6. the tsset settings when t() is omitted; t() alone: one series
use `base', clear
xtset person day
xtmipolateu calories
chk tsset `"r(panelvar) == "person" & r(N_groups) == 3"'
use `base', clear
g long tt = _n
xtset person day
xtmipolateu calories, t(tt)
loc pv "`r(panelvar)'"
chk t_only `"r(N_groups) == 1 & "`pv'" == """'
use `base', clear
tsset, clear
cap xtmipolateu calories
chk no_t "_rc == 198"
* 7. several and string panel variables, panels with missing panel values
use `base', clear
g str8 who = cond(person == 1, "Tess", cond(person == 2, "Sam", "Arnold"))
g byte half = day > td(30jun2002)
replace who = "" in 1/10
xtmipolateu calories, i(who half) t(day)
chk multi "r(N_groups) == 7 & rowsof(r(missing)) == 7"
mat M = r(missing)
loc rn : rownames M
chk multi_rows `"`"`rn'"' == "1 2 3 4 5 6 7""'
* 8. wildcards in the varlist and in i() (as in the templates)
use `base', clear
g double _a_xb = calories
g double _b_xb = kcal
g long cpa21m = person
xtmipolateu _*_xb, i(cpa*m) t(day) spline epolate
chk wild "! mi(_a_xb, _b_xb) & r(N_groups) == 3"
* 9. a panel without observations stays missing; onerror()
use `base', clear
replace calories = . if person == 3
xtmipolateu calories, i(person) t(day)
mat F = r(filled)
qui count if mi(calories) & person == 3
chk empty_panel "r(N) == 365 & F[3,1] == 0"
use `base', clear
cap xtmipolateu calories, i(person) t(day) ties(min)
chk mip_error "_rc == 198"
cap xtmipolateu calories, i(person) t(day) ties(min) onerror(warn)
chk onerror_warn "_rc == 0 & el(r(summary), 1, 6) == 198"
cap xtmipolateu calories, onerror(no) i(person) t(day)
chk onerror_bad "_rc == 198"
* 10. option checks
use `base', clear
cap xtmipolateu calories, i(person) t(day) put(html)
chk put_bad "_rc == 198"
cap xtmipolateu calories, i(person) t(day) nformat(abc)
chk nformat_bad "_rc == 120"
cap xtmipolateu calories, i(day) t(day)
chk t_in_i "_rc == 198"
cap xtmipolateu person, i(person) t(day)
chk v_in_i "_rc == 198"
* 11. export(): statistics of the original and the completed series
use `base', clear
xtmipolateu calories kcal, i(person) t(day) ///
	export(delimited using "xtm_stats.csv", replace)
preserve
import delimited using "xtm_stats.csv", clear
chk exp_rows `"_N == 6 & variable[1] == "calories" & variable[4] == "kcal""'
chk exp_cols "n == 271 & filled == n_hat - n"
restore
* 12. reports: docx and pdf (the document stays open without saving())
use `base', clear
xtmipolateu calories kcal, i(person) t(day) put(docx) sa("xtm.docx", replace)
chk docx `"fileexists("xtm.docx")"'
putpdf clear
putpdf begin
xtmipolateu calories, i(person) t(day) put(pdf) pbreak title("My report")
putpdf save "xtm.pdf", replace
chk pdf `"fileexists("xtm.pdf")"'
* 13. the data stay sorted as before
use `base', clear
gsort -day person
g long o = _n
xtmipolateu calories, i(person) t(day)
chk order "o == _n"
* 14. pchip and idw also in panels with no or one missing value, or one day
use `base', clear
xtmipolateu calories, i(person) t(day)
g byte half = day > td(30jun2002)
cap xtmipolateu calories, i(person half) t(day) pchip
chk pchip_complete "_rc == 0"
use `base', clear
replace calories = 1 if mi(calories) & _n != 5
cap xtmipolateu calories, i(person) t(day) pchip
chk pchip_one "_rc == 0 & r(summary)[1,3] == 1"
use `base', clear
egen gg = group(person)
mipolate calories day, by(gg) gen(ref) pchip
xtmipolateu calories, i(person) t(day) pchip gen(p_)
chk pchip_same "reldif(p_calories, cond(mi(calories), ref, calories)) < 1e-6"
drop ref
mipolate calories day, by(gg) gen(ref) idw2(3)
xtmipolateu calories, i(person) t(day) idw2(3) gen(i_)
chk idw_same "reldif(i_calories, cond(mi(calories), ref, calories)) < 1e-6"
use `base', clear
g pp = cond(_n == 1, 99, person)
replace calories = 5 in 1
cap xtmipolateu calories, i(pp) t(day) idw
chk idw_one_day "_rc == 0"

* 15. Equal clock distances, an empty panel and a missing time
clear
input byte id byte hour byte y
1 0 10
1 3  .
1 6 30
2 3  .
1 .  .
end
generate double t = tc(29mar2020 00:30:00) + hour * 3600000
format t %tc
xtmipolateu y, i(id) t(t) nearest generate(c_) flag(f_)
chk midpoint "c_y[2] == 20 & f_y[2] == 1"
chk empty_nearest "missing(c_y[4]) & f_y[4] == 0"
chk missing_time "missing(c_y[5]) & missing(f_y[5])"
xtmipolateu y, i(id) t(t) nearest ties(after) generate(a_)
chk later "a_y[2] == 30"

di as txt "T|DONE"
