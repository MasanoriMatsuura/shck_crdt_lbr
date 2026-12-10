** Analysis for Time Use Data
** 2026/01/08
**ssc install suregr
global fig = "C:\Users\mm_wi\Documents\research\brac_credit\data\figure"
global tab = "C:\Users\mm_wi\Documents\research\brac_credit\data\table"

cd "C:\Users\mm_wi\Documents\research\brac_credit\data\stata_climate_year"

use panel_with_timeuse.dta, clear

** Define globals for Time Use outcomes (from JHR replication code)
** hr_wage: wage employment
** hr_farm_self_employ: farm self-employment
** hr_non_farm_self: non-farm self-employment
** hr_Salary: salary employment
** hr_hh_activities: household chores
** hr_non_econ_act: non-economic activities
** hr_reading: reading/studying
** hr_oth_service: other services
** hr_leisure: leisure

** Composite variables (as per JHR do-file)
label var  hr_wage_sal "Wage/Salaried employment" 
label var hr_self_employment "Self employment"

global timeuse_outcome hr_wage_sal hr_self_employ hr_farm_self_employ hr_non_farm_self hr_hh_activities hr_reading hr_leisure hr_non_econ_act_rev

global control hh_lit hh_age hh_adlt cov_month_20yr 


** Figure 2: Pie chart of time use
graph pie $timeuse_outcome if !missing(age_group), ///
    by(age_group women, title("Time use by age group and sex") note("")) ///
    cw ///
    plabel(_all percent, format(%4.1f) size(small)) ///
    legend(pos(6) rows(2) size(small))

graph export "$fig\pie_timeuse_age.png", replace width(2400)
	
** Table 2: credit access and labor reallocation
eststo clear
use panel_with_timeuse.dta, clear

foreach var in $timeuse_outcome {

    eststo `var':regress `var' c.post##c.program  if child==0, cluster(idno)
    
    qui summ `var' if program == 0 & year == 2 & age > 14 & age < 65
    estadd scalar control_mean = r(mean)
}
esttab using "$tab\table2.rtf", ///
    b(%4.3f) se(%4.3f) ///
    replace nogaps ///
    starlevels(* 0.1 ** 0.05 *** 0.01) ///
    label nocons ///
    mtitles("Wage" "Self-emp" "Farm" "Non-farm" "HH chores" "Studying" "Leisure" "Non-econ activities") ///
    stats(control_mean N r2, fmt(%4.3f %9.0fc %4.3f) labels("Endline Control Mean" "Observations" "R-squared"))

* Multiple hypothesis testing
eststo clear
use panel_with_timeuse.dta, clear

tempname memhold
tempfile pvals_adult
postfile `memhold' str20 outcome double pval using `pvals_adult'

foreach var in $timeuse_outcome {
    eststo `var': regress `var' c.post##c.program if child==0, cluster(idno)
    
    matrix M = r(table)
    local p = M["pvalue", "c.post#c.program"]
    post `memhold' ("`var'") (`p')
    
    qui summ `var' if program == 0 & year == 2 & age > 14 & age < 65
    estadd scalar control_mean = r(mean)
}
postclose `memhold'

preserve
use `pvals_adult', clear
qqvalue pval, method(simes) qvalue(q_bh_adult)
list
restore

**Table 3 Credit access on labor allocation (child)
eststo clear

foreach var in $timeuse_outcome {
	//winsor2 `var' , replace cuts(0 99.5) trim

    eststo `var':reg `var' c.post##c.program  if child==1, cluster(idno)
    
    qui summ `var' if program == 0 & year == 2 & child==1
    estadd scalar control_mean = r(mean)
}
esttab using "$tab\table3.rtf", ///
    b(%4.3f) se(%4.3f) ///
    replace nogaps ///
    starlevels(* 0.1 ** 0.05 *** 0.01) ///
    label nocons ///
    mtitles("Wage" "Self-emp" "Farm" "Non-farm" "HH chores" "Studying" "Leisure" "Non-econ activities") ///
    stats(control_mean N r2, fmt(%4.3f %9.0fc %4.3f) labels("Endline Control Mean" "Observations" "R-squared"))
	
* Multiple hypothesis testing
eststo clear
use panel_with_timeuse.dta, clear

tempname memhold
tempfile pvals_child
postfile `memhold' str20 outcome double pval using `pvals_child'

foreach var in $timeuse_outcome {
    eststo `var': regress `var' c.post##c.program if child==1, cluster(idno)
    
    matrix M = r(table)
    local p = M["pvalue", "c.post#c.program"]
    post `memhold' ("`var'") (`p')
    
    qui summ `var' if program == 0 & year == 2 & age > 14 & age < 65
    estadd scalar control_mean = r(mean)
}
postclose `memhold'

preserve
use `pvals_child', clear
qqvalue pval, method(simes) qvalue(q_bh_child)
list
restore

** Table 5: Drought, credit, labor (Adult)
eststo clear
foreach var in $timeuse_outcome {
    
    eststo `var': reg `var' c.program##c.post##c.spei_drought_dum if child==0, cluster(idno)

}
esttab using "$tab\table5.rtf", ///
    b(%4.3f) se(%4.3f) ///
    replace nogaps ///
    starlevels(* 0.1 ** 0.05 *** 0.01) ///
    label nocons ///
    mtitles("Wage" "Self-emp" "Farm" "Non-farm" "HH chores" "Studying" "Leisure" "Non-econ activities") ///
    stats(N r2, fmt(%9.0fc %4.3f) labels("Observations" "R-squared"))


** Table 6: Drought, credit, labor (Children)
foreach var in $timeuse_outcome {    
    eststo `var': reg `var' c.program##c.post##c.spei_drought_dum if child==1, cluster(bocd)

}
esttab using "$tab\table6.rtf", ///
    b(%4.3f) se(%4.3f) ///
    replace nogaps ///
    starlevels(* 0.1 ** 0.05 *** 0.01) ///
    label nocons ///
    mtitles("Wage" "Self-emp" "Farm" "Non-farm" "HH chores" "Studying" "Leisure" "Non-econ activities") ///
    stats(N r2, fmt(%9.0fc %4.3f) labels("Observations" "R-squared"))

** Table 9: Gendered effects of drought, credit on labor (Children)
foreach var in $timeuse_outcome {    
    eststo `var': reg `var' c.program##c.post##c.spei_drought_dum if child==1 & women==0, cluster(bocd)

}
esttab using "$tab\table9_1.rtf", ///
    b(%4.3f) se(%4.3f) ///
    replace nogaps ///
    starlevels(* 0.1 ** 0.05 *** 0.01) ///
    label nocons ///
    mtitles("Wage" "Self-emp" "Farm" "Non-farm" "HH chores" "Studying" "Leisure" "Non-econ activities") ///
    stats(N r2, fmt(%9.0fc %4.3f) labels("Observations" "R-squared"))
	
foreach var in $timeuse_outcome {    
    eststo `var': reg `var' c.program##c.post##c.spei_drought_dum if child==1 & women==1, cluster(bocd)

}
esttab using "$tab\table9_2.rtf", ///
    b(%4.3f) se(%4.3f) ///
    replace nogaps ///
    starlevels(* 0.1 ** 0.05 *** 0.01) ///
    label nocons ///
    mtitles("Wage" "Self-emp" "Farm" "Non-farm" "HH chores" "Studying" "Leisure" "Non-econ activities") ///
    stats(N r2, fmt(%9.0fc %4.3f) labels("Observations" "R-squared"))
	
