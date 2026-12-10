** Analysis
** 2026/10/29
** Masanori Matsuura

global fig = "C:\Users\mm_wi\Documents\research\brac_credit\data\fig_shock"
global tab = "C:\Users\mm_wi\Documents\research\brac_credit\data\table_shock"

cd "C:\Users\mm_wi\Documents\research\brac_credit\data\stata_climate_year"

use panel_year.dta, clear

global control L_hh_lit L_hh_age L_hh_adlt cov_month_20yr 
global control1  hh_lit hh_age hh_size cov_month_20yr 

**Table 1:Descriptive statistics and Balance test (Baseline Means/SDs and Difference)
eststo clear
eststo control: estpost summarize spei_drought_dum chld_w_dummy chld_w edu_exp d_stp_schl d_nvr_shl female hh_lit hh_age boy hh_adlt  if program==0 & phase==2012
eststo treated: estpost summarize spei_drought_dum chld_w_dummy chld_w edu_exp d_stp_schl d_nvr_shl female hh_lit hh_age boy hh_adlt if program==1 & phase==2012
eststo diff: estpost ttest spei_drought_dum chld_w_dummy chld_w edu_exp d_stp_schl d_nvr_shl female hh_lit hh_age boy hh_adlt if phase==2012, by(program)

esttab treated control  diff using $tab\table1.rtf, ///
    cells("mean(pattern(1 1 0) fmt(3)) b(pattern(0 0 1) star fmt(3))" ///
          "sd(pattern(1 1 0) par fmt(3)) se(pattern(0 0 1) par fmt(3))") ///
    label nogaps replace ///
    mtitles("Treatment" "Control" "Difference") ///
    title("Balance Test")
eststo clear

** Table 2: Impact of BCUP on Child Labor 
eststo clear
xtset idno year

wcbregress chld_w_dummy c.program L_chld_w_dummy,  group(bocd) // $control
qui summ chld_w_dummy if program == 0 & year==1
outreg2 using "$tab\table4.xls", replace label addstat("Endline control mean", `r(mean)') dec(2)

wcbregress chld_w c.program L_chld_w, group(bocd) // $control
qui summ chld_w if program == 0 & year==1
outreg2 using "$tab\table4.xls", append label addstat("Endline control mean", `r(mean)') dec(2)


** Table 7: Impact of rainfall variability and credit on schooling
use panel_year.dta, clear

eststo clear
xtset idno year

wcbregress edu_exp c.spei_drought_dum##c.program L_edu_exp, group(bocd)
qui summ edu_exp if program == 0 & year==1
outreg2 using "$tab\table7.xls", replace label addstat("Endline control mean", `r(mean)') dec(2)

foreach out in d_stp_schl d_nvr_shl {
	wcbregress	`out' c.spei_drought_dum##c.program L_`out' , group(bocd)
    qui summ `out' if program == 0 & year==1
	outreg2 using "$tab\table7.xls", append label addstat("Endline control mean", `r(mean)') dec(2)

}


** Mechanism

***Table 7: Impact of rainfall variability and credit on Credit Market Participation
use panel_year.dta, clear

xtset idno year

eststo clear
local cr_institution "crdt_bnk crdt_ng crdt_inf crdt_accss"
wcbregress bcp_uptake c.neg_rain##c.treat L_bcp_uptake, group(cluster bocd)
qui summ bcp_amt if program == 0 & year==1
outreg2 using "$tab\table7_a.xls", replace label addstat("Endline control mean", `r(mean)') dec(3)

foreach out of loc cr_institution {
     wcbregress `out' c.neg_rain##c.treat , group(bocd)
	 lincom c.L_cov_year_20yr + 1*c.L_cov_year_20yr#c.program	
	 qui summ `out' if program == 0 & year==1
	 outreg2 using "$tab\table7_a.xls", append label addstat("Endline control mean", `r(mean)') dec(3)

}
eststo clear



** Table 8: Impact of uncertainty and credit on agricultural input
use panel_year.dta, clear

eststo clear
xtset idno year

wcbregress cultivatedland c.program##c.spei_drought_dum L_cultivatedland, group( bocd)
	qui summ cultivatedland if program == 0 & year==1
outreg2 using "$tab\table8.xls", replace label addstat("Endline control mean", `r(mean)') dec(3)

local outcome "exp_fertilizer exp_pesticide "

foreach out of loc outcome {
	xtset idno year
	wcbregress `out' c.program##c.spei_drought_dum  L_`out', group(bocd)
	qui summ `out' if program == 0 & year==1
    summ cov_year_20yr
	outreg2 using "$tab\table8.xls", append label addstat("Endline control mean", `r(mean)') dec(3)
}

eststo clear


** Appendix
*** Table A2 Disentangling Income Shocks from Income Uncertainty:  Effect of rainfall Variability on agricultural outcome and treatment status

use panel_year.dta, clear
eststo clear
xtset idno year

gen L_agg_yield = L.agg_yield

reg agg_yield c.spei_drought_dum##c.program c.spei_wet_dum##c.program L_agg_yield , vce(cluster bocd) //drought c.spei_wet_dum##c.program##c.post
reg ag_income c.spei_drought_dum##c.program c.spei_wet_dum##c.program L_ag_income, vce(cluster bocd) //drought 


//##c.cov_year_20yr c.cov_year_20yr##c.temp_cov_year_20yr c.temp_cov_year_20yr##c.temp_cov_year_20yr
* 2. Immediately execute boottest
boottest c.cov_year_20yr, reps(200)
boottest c.cov_year_20yr#c.cov_year_20yr, reps(200)

outreg2 using "$tab\table_a2.xls", replace dec(2) label stats(coef se)

areg c.cov_year_20yr treat female hh_lit hh_age hh_adlt i.year, absorb(idno) vce(cluster bocd)
boottest treat, reps(200)
outreg2 using "$tab\table_a2.xls", append dec(2) label stats(coef se)

 
** Robustness checks
** Table A3 Temperature uncertainty and credit on Child Labor 
use panel_year.dta, clear
eststo clear

gen L_temp_cov_year_20yr = L.temp_cov_year_20yr
xtset idno year
winsor2 chld_w , replace cuts(0 99.5) trim

wcbregress chld_w_dummy L_temp_cov_year_20yr program L_chld_w_dummy , group(bocd)
qui summ chld_w_dummy if program == 0 & year==1
outreg2 using "$tab\table_a3.xls", replace label addstat("Endline control mean", `r(mean)') dec(2)


wcbregress chld_w L_temp_cov_year_20yr program L_chld_w, group(bocd)
qui summ chld_w if program == 0 & year==1
outreg2 using "$tab\table_a3.xls", append label addstat("Endline control mean", `r(mean)') dec(2)

wcbregress chld_w_dummy c.L_temp_cov_year_20yr##c.program L_chld_w_dummy , group(bocd)
lincom c.L_temp_cov_year_20yr + 1*c.L_temp_cov_year_20yr#c.program	
qui summ chld_w_dummy if program == 0 & year==1
outreg2 using "$tab\table_a3.xls", append label addstat("Endline control mean", `r(mean)') dec(2)


wcbregress chld_w c.L_temp_cov_year_20yr##c.program L_chld_w, group(bocd)
lincom c.L_temp_cov_year_20yr + 1*c.L_temp_cov_year_20yr#c.program	
qui summ chld_w if program == 0 & year==1
outreg2 using "$tab\table_a3.xls", append label addstat("Endline control mean", `r(mean)') dec(2)

eststo clear

**Table A4 Impact of uncertainty and credit on Child Labor 
** Using rainfall variabilitiy in 10 years
use panel_year.dta, clear
xtset idno year
winsor2 chld_w , replace cuts(0 99.5) trim

wcbregress chld_w_dummy c.L_cov_year_10yr c.program L_chld_w_dummy, group(bocd) // $control
qui summ chld_w_dummy if program == 0 & year==1
outreg2 using "$tab\table_a4.xls", replace label addstat("Endline control mean", `r(mean)') dec(2)

wcbregress chld_w c.L_cov_year_10yr c.program L_chld_w, group(bocd) // $control
qui summ chld_w if program == 0 & year==1
outreg2 using "$tab\table_a4.xls", append label addstat("Endline control mean", `r(mean)') dec(2)

wcbregress chld_w_dummy c.L_cov_year_10yr##c.program L_chld_w_dummy, group(bocd) // $control
qui summ chld_w_dummy if program == 0 & year==1

outreg2 using "$tab\table_a4.xls", append label addstat("Endline control mean", `r(mean)') dec(2)

wcbregress chld_w c.L_cov_year_10yr##c.program L_chld_w, group(bocd) // $control
qui summ chld_w if program == 0 & year==1
outreg2 using "$tab\table_a4.xls", append label addstat("Endline control mean", `r(mean)') dec(2)
eststo clear

eststo clear

