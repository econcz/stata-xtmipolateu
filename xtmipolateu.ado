*! version 2.0.0  11dec2026  I I Bolotov
program define xtmipolateu, rclass sortpreserve
	version 16.0
	/*
		Inter- and extrapolates the missing values of one or more variables
		in every panel of a panel or multidimensional dataset, or in a single
		time series, with mipolate (Cox, SSC), the sister program of
		xtarimau, xtetsu and xtrevu. The values are replaced in place or
		saved under a prefix, the filled values can be marked, the numbers
		of missing and filled values are returned for every panel, and the
		descriptive statistics of the original and the completed series can
		be exported and written, with graphs, to a report document made with
		putdocx or putpdf.
		The Python, R and Julia versions are the packages pypanelmipolate,
		rpanelmipolate and PanelMipolate.jl.

		Author: Ilya Bolotov, MBA, Ph.D.
		Date: 11 December 2026
	*/
	tempname summ miss fill row
	tempfile stats
	// check for mipolate
	cap which mipolate
	if _rc {
		di as err "mipolate not found; type {bf:ssc install mipolate}"
		exit 499
	}
	// replay last result
	if replay() {
		if _by() {
			error 190
		}
		cap confirm mat r(summary)
		if _rc {
			di as err "results of xtmipolateu not found"
			exit 301
		}
		mat `summ' = r(summary)
		cap mat `miss' = r(missing)
		cap mat `fill' = r(filled)
		loc N_groups = r(N_groups)
		foreach m in method varlist panelvar timevar {
			loc `m' `"`r(`m')'"'
		}
		_xtmipolateu_print `summ' "`method'"
		ret mat summary = `summ'
		cap ret mat missing = `miss'
		cap ret mat filled = `fill'
		ret sca N_groups = `N_groups'
		foreach m in method varlist panelvar timevar {
			ret loc `m' `"``m''"'
		}
		exit 0
	}
	// syntax
	syntax varlist(numeric) [if] [in] [,									///
		I(varlist) T(varname numeric) GENerate(string) FLAG(string)			///
		ONerror(string) TRACE export(string asis) PUT(string) PBReak		///
		NFORmat(string) SAving(string asis) TItle(string) *			///
	]
	// adjust and preprocess options
	loc noi     = cond("`trace'" != "", "noisily", "")
	loc onerror = cond(`"`onerror'"' == "", "stop", strlower(`"`onerror'"'))
	loc put     = strlower(trim(`"`put'"'))
	loc nformat = cond(`"`nformat'"' != "", trim(`"`nformat'"'), "%9.2fc")
	loc title   = cond(`"`title'"' != "", `"`title'"',						///
				  "Interpolation and extrapolation of missing values")
	if ! inlist(`"`onerror'"', "stop", "warn", "skip") {
		di as err "onerror() must be stop, warn or skip"
		exit 198
	}
	if ! inlist(`"`put'"', "", "docx", "pdf") {
		di as err "put() must be docx or pdf"
		exit 198
	}
	cap confirm format `nformat'
	if _rc {
		di as err "nformat() must be a numeric format"
		exit 120
	}
	foreach p in generate flag {
		if `"``p''"' != "" {
			cap confirm name ``p''
			if _rc | wordcount(`"``p''"') > 1 {
				di as err "`p'() must be a prefix of new variable names"
				exit 198
			}
			foreach v of local varlist {
				confirm new variable ``p''`v'
			}
		}
	}
	_xtmipolateu_method, `options'
	/* pchip and idw are computed here, with the formulas of mipolate, which
	   stops with an error when a panel has no or one missing value (pchip)
	   or only one time point (idw)                                          */
	loc own = inlist("`base'", "pchip", "idw") & "`rest'" == ""
	// the time and panel variables: t() and i(), else the tsset settings
	if "`t'" == "" {
		cap qui tsset
		if _rc | "`r(timevar)'" == "" {
			di as err "option t() required: specify it or {bf:tsset} the data"
			exit 198
		}
		loc t `r(timevar)'
		if "`i'" == "" {
			loc i `r(panelvar)'
		}
	}
	if `: list t in i' {
		di as err "t() may not be one of the variables of i()"
		exit 198
	}
	loc both : list i & varlist
	if `: list t in varlist' | "`both'" != "" {
		di as err "the variables to fill may not be in t() or i()"
		exit 198
	}
	marksample touse, novarlist
	markout `touse' `t'
	qui count if `touse'
	if ! r(N) {
		error 2000
	}
	tempvar g m0 f0 hat
	if "`i'" != "" {
		qui egen `g' = group(`i') if `touse', missing label
	}
	else {
		qui g byte `g' = 1 if `touse'
	}
	qui sum `g', meanonly
	loc G = r(max)
	/* row names: the panel values of one integer panel variable, else the
	   numbers of the groups (in the order of egen group)                    */
	loc rnames
	if wordcount("`i'") == 1 {
		cap confirm numeric variable `i'
		if ! _rc {
			qui count if `touse' & (mi(`i') | `i' != floor(`i'))
			if ! r(N) {
				qui levelsof `i' if `touse', loc(rnames)
			}
		}
	}
	if "`rnames'" == "" {
		numlist "1/`G'"
		loc rnames `r(numlist)'
	}
	// perform mipolate in every panel (option by() of mipolate)
	loc k = 0
	loc keepv
	foreach v of local varlist {
		loc ++k
		cap drop `hat'
		if `own' {
			cap `noi' _xtmipolateu_own `v' `t' `touse' `g' `hat'			///
				`base' `power'
		}
		else {
			cap `noi' mipolate `v' `t' if `touse', by(`g') gen(`hat') `options'
		}
		loc rc = _rc
		if `rc' == 1 {
			exit 1
		}
		if `rc' & "`onerror'" == "stop" {
			di as err "`v': mipolate failed"
			exit `rc'
		}
		if `rc' & "`onerror'" == "warn" {
			di as txt "warning: `v': mipolate failed with r(`rc')"
		}
		if `rc' {
			qui g `hat' = .
		}
		qui {
			cap drop `m0' `f0'
			g byte `m0' = `touse' & mi(`v')
			g byte `f0' = `m0' & ! mi(`hat')
			mata: _xtmipolateu_count("`g' `m0' `f0'", "`touse'", `G',		///
									 "`miss'", "`fill'", `k')
			count if `touse'
			loc n = r(N)
			count if `m0'
			loc n0 = r(N)
			count if `f0'
			loc n1 = r(N)
			mat `row' = (`n', `n0', `n1', `n0' - `n1',						///
						 cond(`n0', `n1' / `n0', .), `rc')
			mat `summ' = nullmat(`summ') \ `row'
			/* keep the original values and the marks for the statistics */
			if trim(`"`export'`put'"') != "" {
				tempvar o`k' c`k' f`k'
				clonevar `o`k'' = `v' if `touse'
				g byte `f`k'' = `f0'
			}
			/* the completed series: in place or under generate()        */
			loc lbl = "`v' (completed by mipolate, `method')"
			if "`generate'" != "" {
				clonevar `generate'`v' = `v'
				replace  `generate'`v' = `hat' if `f0'
				label var `generate'`v' "`lbl'"
				loc cv `generate'`v'
			}
			else {
				replace `v' = `hat' if `f0'
				loc cv `v'
			}
			if trim(`"`export'`put'"') != "" {
				clonevar `c`k'' = `cv' if `touse'
				loc cvars `cvars' `c`k''
				loc fvars `fvars' `f`k''
			}
			if "`flag'" != "" {
				g byte `flag'`v' = `f0' if `touse'
				label var `flag'`v' "`v' filled by mipolate (1 = yes)"
			}
		}
		if "`noi'" == "" {
			di as txt "." _continue
		}
	}
	di ""
	mat rownames `summ' = `varlist'
	mat colnames `summ' = N missing filled remaining share rc
	mat rownames `miss' = `rnames'
	mat rownames `fill' = `rnames'
	mat colnames `miss' = `varlist'
	mat colnames `fill' = `varlist'
	_xtmipolateu_print `summ' "`method'"
	// the statistics of the original and the completed series by panel
	if trim(`"`export'`put'"') != "" {
		preserve
		qui {
			keep if `touse'
			tempfile base
			save `base'
			loc k = 0
			foreach v of local varlist {
				loc ++k
				tempfile s`k'
				use `base', clear
				keep `g' `i' `o`k'' `c`k'' `f`k''
				collapse (count) N = `o`k'' (mean) mean = `o`k''			///
						 (sd) sd = `o`k'' (min) min = `o`k''				///
						 (max) max = `o`k'' (count) N_hat = `c`k''		///
						 (mean) mean_hat = `c`k'' (sd) sd_hat = `c`k''		///
						 (min) min_hat = `c`k'' (max) max_hat = `c`k''		///
						 (sum) filled = `f`k'', by(`g' `i')
				g str32 variable = "`v'"
				g int _k = `k'
				save `s`k''
			}
			use `s1', clear
			forv j = 2/`k' {
				append using `s`j''
			}
			sort _k `g'
			drop _k
			order variable `i' N mean sd min max N_hat mean_hat sd_hat		///
				  min_hat max_hat filled
			label var variable "variable"
			label var N        "observations, original series"
			label var mean     "mean, original series"
			label var sd       "standard deviation, original series"
			label var min      "minimum, original series"
			label var max      "maximum, original series"
			label var N_hat    "observations, completed series"
			label var mean_hat "mean, completed series"
			label var sd_hat   "standard deviation, completed series"
			label var min_hat  "minimum, completed series"
			label var max_hat  "maximum, completed series"
			label var filled   "number of filled values"
			save `stats'
			drop `g'
		}
		if trim(`"`export'"') != "" {
			export `export'
		}
		restore
	}
	// the report document: a summary, then a graph and a table per variable
	if "`put'" != "" {
		_xtmipolateu_put, put(`put') summ(`summ') stats(`stats')			///
			varlist(`varlist') i(`i') t(`t') g(`g') touse(`touse')			///
			method(`method') nformat(`nformat') title(`"`title'"')			///
			`pbreak' cvars(`cvars') fvars(`fvars') saving(`saving')
	}
	// return output
	ret mat summary = `summ'
	ret mat missing = `miss'
	ret mat filled  = `fill'
	ret sca N_groups = `G'
	ret loc method   `"`method'"'
	ret loc varlist  `"`varlist'"'
	ret loc panelvar `"`i'"'
	ret loc timevar  `"`t'"'
end

program define _xtmipolateu_method
	/* the method of mipolate (linear by default) for the output             */
	syntax [, Epolate Linear Cubic Spline Idw Idw2(string) Pchip Forward	///
			  Backward Nearest Groupwise *]
	loc m `linear' `cubic' `spline' `idw' `pchip' `forward' `backward'		///
		  `nearest' `groupwise'
	if "`idw2'" != "" & "`idw'" == "" {
		loc m `m' idw(`idw2')
	}
	if "`m'" == "" {
		loc m linear
	}
	c_local base    `=cond("`m'" == "idw(`idw2')", "idw", "`m'")'
	if "`epolate'" != "" {
		loc m `m' epolate
	}
	c_local method  `m'
	c_local rest    `options'
	c_local power = cond("`idw2'" != "", "`idw2'", "2")
end

program define _xtmipolateu_own
	/* pchip or idw of mipolate in every panel: the mean of the nonmissing
	   values of each time point, interpolated where it is missing (pchip:
	   if the panel has at least 3 time points with values)                  */
	args v t touse g hat method power
	confirm number `power'
	if `power' < 0 {
		di as err "idw2() must be nonnegative"
		exit 198
	}
	qui g double `hat' = .
	mata: _xtmipolateu_own("`g' `t' `v'", "`touse'", "`hat'", "`method'",	///
		`power')
end

program define _xtmipolateu_print
	args summ method
	di as res _n "Missing values filled by mipolate"						///
			  as txt " (`method'):"
	di as txt _n "{hline 13}{c TT}{hline 56}"
	di as txt %12s "variable" " {c |}" %9s "N" %10s "missing" %9s "filled"	///
			  %11s "remaining" %9s "share" %8s "rc"
	di as txt "{hline 13}{c +}{hline 56}"
	forv j = 1/`=rowsof(`summ')' {
		loc v : word `j' of `: rownames `summ''
		di as txt %12s abbrev("`v'", 12) " {c |}" as res					///
			%9.0g `summ'[`j',1] %10.0g `summ'[`j',2] %9.0g `summ'[`j',3]	///
			%11.0g `summ'[`j',4] %9.4f `summ'[`j',5] %8.0g `summ'[`j',6]
	}
	di as txt "{hline 13}{c BT}{hline 56}"
	mata: st_local("failed", strofreal(sum(st_matrix("`summ'")[,6] :!= 0)))
	if `failed' {
		di as txt "failed: `failed' variable(s) (see column rc of r(summary))"
	}
end

program define _xtmipolateu_put
	syntax, put(string) summ(string) stats(string) varlist(string)			///
		t(string) g(string) touse(string) method(string) nformat(string)	///
		title(string) cvars(string) fvars(string)						///
		[i(string) PBReak saving(string asis)]
	tempfile png
	loc png `"`png'.png"'
	tempname T
	cap put`put' begin										// if not open
	qui {
		put`put' paragraph, halign(center)
		put`put' text ("`title'"), bold
		put`put' paragraph
		sum `g' if `touse', meanonly
		loc G = r(max)
		put`put' text ("Missing values of `: word count `varlist''"		///
					   + " variable(s) in " + cond("`i'" != "",			///
					   "`G' panel(s) of `i'", "one time series")			///
					   + " with the time variable `t' were filled by"		///
					   + " mipolate (`method').")
		preserve
		drop _all
		qui svmat double `summ', names(col)
		g str32 variable = ""
		loc r : rownames `summ'
		forv j = 1/`=rowsof(`summ')' {
			replace variable = "`: word `j' of `r''" in `j'
		}
		order variable
		format N missing filled remaining rc %12.0fc
		format share %9.4f
		put`put' table xtmipolateu_summary = data(_all), varnames			///
			border(all, nil)
		put`put' table xtmipolateu_summary(1,.), bold border(bottom)		///
			halign(center)
		put`put' table xtmipolateu_summary(.,1), bold
		put`put' table xtmipolateu_summary(2/`=_N+1', 2/7), halign(right)
		restore
		loc j = 0
		foreach v of local varlist {
			loc ++j
			put`put' pagebreak
			put`put' paragraph
			loc lbl : var label `v'
			put`put' text ("`v'" + cond(`"`lbl'"' != "", ": `lbl'", "")),	///
				bold
			/* graph: the completed series with the filled values marked */
			preserve
			use `stats', clear
			keep if variable == "`v'"
			loc nfill = 0
			cap sum filled, meanonly
			if ! _rc loc nfill = r(sum)
			restore
			preserve
			keep if `touse'
			cap _xtmipolateu_graph `: word `j' of `cvars''				///
				`: word `j' of `fvars'' `t' `g' "`i'" "`png'" `v'
			if ! _rc {
				put`put' paragraph, halign(center)
				put`put' image "`png'", width(6)
			}
			restore
			if "`pbreak'" != "" {
				put`put' pagebreak
			}
			/* table: statistics of the original and completed series   */
			preserve
			use `stats', clear
			keep if variable == "`v'"
			drop variable `g'
			loc ni : word count `i'
			loc nc = c(k)
			put`put' paragraph
			put`put' text ("Original and completed series (_hat) of `v'"	///
						   + " by panel; filled values: `nfill'.")
			put`put' table `v' = data(_all), varnames border(all, nil)
			put`put' table `v'(.,.), font("", 8)
			put`put' table `v'(1,.), bold border(bottom) halign(center)
			if `ni' {
				put`put' table `v'(.,1/`ni'), bold
			}
			put`put' table `v'(2/`=_N+1', `=`ni'+1'/`nc'), halign(right)	///
				nformat(`nformat')
			ds
			loc all `r(varlist)'
			foreach c in N N_hat filled {
				loc pos : list posof "`c'" in all
				put`put' table `v'(2/`=_N+1', `pos'), nformat(%12.0fc)
			}
			restore
		}
		if trim(`"`saving'"') != "" {
			put`put' save `saving'
		}
	}
end

program define _xtmipolateu_graph
	/* the completed series (line) with the filled values marked (circles),
	   one plot per panel                                                    */
	args c f t g i png v
	sum `g', meanonly
	loc by = cond(r(max) > 1, `"by(`g', note("") compact)"', "")
	sort `g' `t'
	twoway (line `c' `t', cmissing(n))										///
		   (scatter `c' `t' if `f', msymbol(Oh)),							///
		   `by' legend(order(1 "completed series" 2 "filled values"))		///
		   ytitle("`v'") xtitle("`t'") xlabel(, angle(45) labsize(small))	///
		   name(_xtmipolateu, replace)
	graph export "`png'", as(png) width(1600) replace
	graph drop _xtmipolateu
end

version 16.0
mata:
// the number of missing and filled values of variable k in every panel
void _xtmipolateu_count(string scalar vars, string scalar touse,
                        real scalar G, string scalar miss,
                        string scalar fill, real scalar k)
{
	real matrix    X, M, F
	real scalar    j

	X = st_data(., vars, touse)
	M = (k > 1 ? st_matrix(miss) : J(G, 0, .))
	F = (k > 1 ? st_matrix(fill) : J(G, 0, .))
	M = M, J(G, 1, 0)
	F = F, J(G, 1, 0)
	for (j = 1; j <= rows(X); j++) {
		M[X[j,1], k] = M[X[j,1], k] + X[j,2]
		F[X[j,1], k] = F[X[j,1], k] + X[j,3]
	}
	st_matrix(miss, M)
	st_matrix(fill, F)
}

// pchip or idw in every panel (columns of vars: panel, time, variable)
void _xtmipolateu_own(string scalar vars, string scalar touse,
                      string scalar hat, string scalar method,
                      real scalar power)
{
	real matrix    X, P, U
	real colvector r, o, z, x, y, w, ok, m
	real scalar    i, j, a, n

	r = selectindex(st_data(., touse))
	X = st_data(r, vars)
	o = order(X, (1, 2))
	X = X[o,.]
	r = r[o]
	z = J(rows(X), 1, .)
	P = panelsetup(X, 1)
	for (i = 1; i <= rows(P); i++) {
		a = P[i,1] - 1
		U = panelsetup(X[|P[i,1],1 \ P[i,2],3|], 2)
		n = rows(U)
		x = y = J(n, 1, .)
		for (j = 1; j <= n; j++) {
			x[j] = X[a+U[j,1],2]
			w = X[|a+U[j,1],3 \ a+U[j,2],3|]
			w = select(w, w :< .)
			if (rows(w)) y[j] = mean(w)
		}
		ok = (y :< .)
		if (method == "pchip" & sum(ok) > 2 & sum(!ok)) {
			y[selectindex(!ok)] = _xtmipolateu_pchipv(select(x, ok),
			                      select(y, ok), select(x, !ok))
		}
		if (method == "idw" & sum(ok) & sum(!ok)) {
			m = selectindex(!ok)
			for (j = 1; j <= rows(m); j++) {
				w = abs(select(x, ok) :- x[m[j]]):^(-power)
				y[m[j]] = sum(select(y, ok) :* w) / sum(w)
			}
		}
		for (j = 1; j <= n; j++) {
			z[|a+U[j,1] \ a+U[j,2]|] = J(U[j,2]-U[j,1]+1, 1, y[j])
		}
	}
	st_store(r, hat, z)
}

// the formulas of pchip() in mipolate 1.2.0 (Cox), for any number of points
real colvector _xtmipolateu_pchipv(real colvector x, real colvector y,
                                   real colvector u)
{
	real scalar    n, j
	real colvector h, delta, d, c, b, k, s

	n     = rows(x)
	h     = x[2::n] - x[1::n-1]
	delta = (y[2::n] - y[1::n-1]) :/ h
	d     = J(n, 1, 0)
	k     = 1 :+ select((1::n-2),
	             sign(delta[1::n-2]) :* sign(delta[2::n-1]) :> 0)
	if (rows(k)) {
		d[k] = (3*h[k] + 3*h[k:-1]) :/ ((2*h[k] + h[k:-1]) :/ delta[k:-1]
		       + (h[k] + 2*h[k:-1]) :/ delta[k])
	}
	d[1]  = _xtmipolateu_pchipend(h[1], h[2], delta[1], delta[2])
	d[n]  = _xtmipolateu_pchipend(h[n-1], h[n-2], delta[n-1], delta[n-2])
	c     = (3*delta - 2*d[1::n-1] - d[2::n]) :/ h
	b     = (d[1::n-1] - 2*delta + d[2::n]) :/ (h:^2)
	k     = J(rows(u), 1, 1)
	for (j = 2; j <= n - 1; j++) {
		k = k + (j :- k) :* (x[j] :<= u)
	}
	s     = u - x[k]
	return(y[k] + s :* (d[k] + s :* (c[k] + s :* b[k])))
}

real scalar _xtmipolateu_pchipend(real scalar h1, real scalar h2,
                                  real scalar del1, real scalar del2)
{
	real scalar    d

	d = ((2*h1 + h2)*del1 - h1*del2) / (h1 + h2)
	if (sign(d) != sign(del1)) d = 0
	else if (sign(del1) != sign(del2) & abs(d) > abs(3*del1)) d = 3*del1
	return(d)
}
end
