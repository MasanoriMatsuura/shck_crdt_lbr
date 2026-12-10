** Merge Time Use Data into Panel Data
** Created on 2026/01/08

clear all
set more off

** Set paths
local data_dir "C:\Users\mm_wi\Documents\research\brac_credit\data\stata_climate_year"
local time_use_file "C:\Users\mm_wi\Documents\research\brac_credit\JHR_replication\time_budget_hh-with_reading_indivdual.dta"

cd "`data_dir'"

use  "`time_use_file'", clear

 merge m:1 idno phase using panel_year.dta
 keep if _merge==3
 gen xx=1 
 bys idno: egen y=sum(xx)
 drop if y==1
 egen total_hrs=rsum(hr_wage hr_farm_self_employ hr_non_farm_self hr_Salary hr_hh_activities hr_non_econ_act hr_reading hr_oth_service hr_leisure)
 
 //keep if age<15
 drop if ( total_hrs <=0 | total_hrs >169)
 //gen post=(phase==2014)
 
 egen hr_wage_sal=rsum(hr_wage hr_Salary hr_oth_service)
 egen hr_self_employment=rsum(hr_farm_self_employ hr_non_farm_self)
 gen discrepency=(168-total_hrs)
 egen hr_non_econ_act_rev=rsum(hr_non_econ_act discrepency)
recode sex (1=0 "Male")(2=1 "Female"), gen(women)

* age group
cap drop age_group
gen age_group = .
replace age_group = 1 if age > 4 & age < 15   
replace age_group = 2 if age > 14 & age < 65  
label define age_lbl 1 "Age: 5-14" 2 "Age: 15-64"
label values age_group age_lbl
recode age_group (1=1 "Child")(2=0 "Adult"), gen(child)
label var child "Children"
** Label Time Use Variables (Referencing JHR Replication)
label var hr_wage "Wage labor"
label var hr_farm_self_employ "Farm self-employment"
label var hr_non_farm_self "Non-farm self-employment"
label var hr_Salary "Salary work"
label var hr_hh_activities "HH chores"
label var hr_non_econ_act "Non-economic activities"
label var hr_non_econ_act_rev "Non-economic activities"
label var hr_reading "Studying"
label var hr_oth_service "Other services"
label var hr_leisure "Leisure"
** Save merged dataset
save panel_with_timeuse.dta, replace




