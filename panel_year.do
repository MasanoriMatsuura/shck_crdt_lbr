clear all
set more off
cd "C:\Users\mm_wi\Documents\research\brac_credit\data\stata_climate_year"

** append 2012 and 2014
use 12.dta, replace
append using 14.dta

gen edu_exp_p = edu_exp/hh_dep
label var edu_exp_p "Education expenditure per child"

replace bcp_uptake=0 if bcp_uptake==.

label var chld_w_dummy "Child labor (dummy)"
label var chld_w_f_dummy "Farm child labor (dummy)"
label var chld_w_n_dummy "Non-farm child labor (dummy)"
foreach dum in chld_w_dummy chld_w_f_dummy chld_w_n_dummy{
	replace `dum'=0 if `dum'==.
}

label var hh_age "Age of HH head"

egen amnt_any=rsum(crdt_amt_bnk crdt_amt_ng crdt_amt_inf bcp_amt)
label var amnt_any "Any credit including BCUP"

recode phase (2012=0 "Pre")(2014=1 "Post"), gen(post)
gen treat = program*post
label var treat "Treatment" 

* education
sort post
gen higher_edu=1 if hh_edu > 2 & post==0
replace higher_edu=1 if hh_edu > 4 & post==1
replace higher_edu=0 if higher_edu==.

* original id for village
egen union=group(upzi unon)

* lag variables
capture merge 1:1 idno phase using "C:\Users\mm_wi\Documents\research\brac_credit\JHR_replication\masterfile.dta", keepusing(q415c2 q417c2 q419c2 q413c2 rentedin owned_land cultivatedland co12a no_of_business co6 co7)
if _rc != 0 {
	merge 1:1 idno year using "C:\Users\mm_wi\Documents\research\brac_credit\JHR_replication\masterfile.dta", keepusing(q415c2 q417c2 q419c2 q413c2 rentedin owned_land cultivatedland co12a no_of_business co6 co7)
}
drop _merge



egen rented_in_others=rsum( q415c2 q419c2)
gen co12a_usd=co12a/80
gen dum_self_employ_non_firm=(no_of_business!=0)

label var program "Exposure to credit access"

gen ln_fertilizer=log(exp_fertilizer+1)
gen ln_pesticide=log(exp_pesticide+1)

* climate variables

gen t_cov_year = cov_year*treat
label var t_cov_year "CoV*Credit"

gen pos_rain = rain_shock if rain_shock > 0
replace pos_rain = 0 if pos_rain == .
gen drought = 1 if rain_shock < -1
replace drought = 0 if drought == .
gen neg_rain=rain_shock if rain_shock < 0
replace neg_rain = 0 if neg_rain == .

gen rain_treat=rain_shock*treat
gen pos_treat=pos_rain*treat
gen neg_treat=neg_rain*treat
gen rain_bcup=bcp_uptake*treat
gen pos_bcup=bcp_uptake*pos_rain
gen neg_bcup=bcp_uptake*neg_rain

gen year = .
replace year = 1 if phase == 2012
replace year = 2 if phase == 2014

xtset idno year
foreach lag of varlist temp_cov_year_10yr temp_cov_year_20yr temp_cov_month_10yr temp_cov_month_20yr cov_year_20yr cov_year_10yr cov_month_20yr cov_month_10yr chld_w_dummy chld_w edu_exp d_stp_schl d_nvr_shl bcp_uptake crdt_bnk crdt_ng crdt_inf crdt_accss bcp_amt crdt_amt_bnk crdt_amt_ng crdt_amt_inf amnt_any q413c2 q417c2 rented_in_others rentedin owned_land cultivatedland d_hyv d_fertilizer d_pesticide ln_fertilizer ln_pesticide exp_fertilizer exp_pesticide boy adlt_median hh_lit hh_age hh_adlt rain_shock rain_shock_m temp_shock temp_shock_m pos_rain neg_rain spei12_survey female ag_income{
	gen L_`lag' = L.`lag'
}

* Create new weather-related variables


gen cov10_treat=L_cov_year_10yr*program
gen cov10_bcup=L_cov_year_10yr*bcp_uptake
gen cov20_treat=L_cov_year_20yr*program
gen cov20_bcup=L_cov_year_20yr*bcp_uptake
gen tempcov10_treat=L_temp_cov_year_10yr*program
gen tempcov10_bcup=L_temp_cov_year_10yr*bcp_uptake
gen tempcov20_treat=L_temp_cov_year_20yr*program
gen tempcov20_bcup=L_temp_cov_year_20yr*bcp_uptake
gen cov10_m_treat = L_cov_month_10yr*program
gen cov10_m_bcup  = L_cov_month_10yr*bcp_uptake
gen cov20_m_treat = L_cov_month_20yr*program
gen cov20_m_bcup  = L_cov_month_20yr*bcp_uptake
label var cov20_m_treat "Monthly Rain CoV (20yr)*Credit"
label var cov20_m_bcup  "Monthly Rain CoV (20yr)*BCUP"
gen tempcov10_m_treat = L_temp_cov_month_10yr*program
gen tempcov10_m_bcup  = L_temp_cov_month_10yr*bcp_uptake
gen tempcov20_m_treat = L_temp_cov_month_20yr*program
gen tempcov20_m_bcup  = L_temp_cov_month_20yr*bcp_uptake
label var tempcov20_m_treat "Monthly Temp CoV (20yr)*Credit"
label var tempcov20_m_bcup  "Monthly Temp CoV (20yr)*BCUP"

gen spei_wet = spei12_survey if spei12_survey > 0
replace spei_wet = 0 if spei_wet == .
label var spei_wet "SPEI-12 Wet (>0)"
gen spei_wet_dum = 1 if spei12_survey > 0
replace spei_wet_dum = 0 if spei_wet_dum == .
label var spei_wet_dum "SPEI-12 Wet Dummy"

gen spei_drought = -spei12_survey if spei12_survey < -1
replace spei_drought = 0 if spei_drought == .
label var spei_drought "SPEI-12 Drought Severity (<-1)"
gen spei_drought_dum = 1 if spei12_survey < -1
replace spei_drought_dum = 0 if spei_drought_dum == .
label var spei_drought_dum "SPEI-12 Drought Dummy"

gen spei_treat = spei12_survey*treat
gen spei_wet_treat = spei_wet*treat
gen spei_drought_treat = spei_drought*treat

gen spei_bcup = spei12_survey*bcp_uptake
gen spei_wet_bcup = spei_wet*bcp_uptake
gen spei_drought_bcup = spei_drought*bcp_uptake

label var spei_treat "SPEI-12*Credit"
label var spei_wet_treat "SPEI-12 Wet*Credit"
label var spei_drought_treat "SPEI-12 Drought*Credit"

gen ln_cov_month_20yr=log(cov_month_20yr)


save panel_year.dta, replace


