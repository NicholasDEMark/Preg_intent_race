
*SET UP
use "data" , clear
local date todays_date

 drop if mat_race_hisp >3

 drop if preg_intent ==.
 g sga = 1 if sga_10 == 1
 replace sga = 0 if sga_10 ==2
 label var sga "Small for Gestational Age"


 *drops missings too
 
 drop if state == "VT"
 
 
  drop if low_bw ==. | sga == . | preterm ==.
  drop if medicaid ==. | mat_ed_cat ==. | mat_age_cat ==.
  
  g unintended = (preg_intent !=1)
  
  save  "data_`date'", replace

 
************************************************************
 use "data_`date'", clear
svyset id [pweight=wtanal], strata(sud_nest) fpc(totcnt)  singleunit(certainty)

************************************************************
****************Descriptives - Table 1***************
************************************************************
svy: tab low_bw mat_race_hisp, col
svy: tab preterm mat_race_hisp, col
svy: tab sga mat_race_hisp, col


svy: tab preg_intent mat_race_hisp, col


svy: tab medicaid mat_race_hisp, col

svy: tab mat_ed_cat mat_race_hisp , col

svy: tab mat_age_cat mat_race_hisp , col

*N's
tab preg_intent mat_race_hisp 


************************************************************
********************Figure 1*************************
************************************************************

 foreach out in preterm low_bw sga {
 	use "data_`date'", clear
	foreach race in White Black Hispanic {

svyset id [pweight=wtanal], strata(sud_nest) fpc(totcnt)  singleunit(certainty)
svy: logit `out'  unintended if `race' ==1 
margins, dydx(unintended) saving(`out'_dydxintent, replace) post 
regsave using tmp/`out'_dydxintent_`race'.dta, replace

svy: logit `out'  unintended  medicaid i.mat_ed_cat i.mat_age_cat  if `race' ==1 
margins, dydx(unintended) saving(`out'_dydxintent, replace) post 
regsave using tmp/`out'_dydxintent_cntrls_`race'.dta, replace
 }
 }
	
	*Unadjusted
 foreach out in preterm low_bw sga  {
 		foreach race in White Black Hispanic {

use tmp/`out'_dydxintent_`race'.dta, clear

	replace var = "`race'" if var == "unintended"
	
	g outcome = "`out'"
	
	g low95 = coef - 2.40*stderr
	g hi95 = coef + 2.40*stderr

save tmp/`out'_dydxintent1_`race'.dta, replace
	}
 }
	*Adjusted
 foreach out in preterm low_bw sga  {
 	 		foreach race in White Black Hispanic {

use tmp/`out'_dydxintent_cntrls_`race'.dta, clear

	replace var = "`race'" if var == "unintended"



	
	g outcome = "`out'"
	
	g low95 = coef - 2.40*stderr
	g hi95 = coef + 2.40*stderr

save tmp/`out'_dydxintent2_`race'.dta, replace
	}
 }
 
 
		
 set scheme stcolor
 clear
  foreach out in preterm low_bw sga  {
 	 		foreach race in White Black Hispanic {
append using  tmp/`out'_dydxintent2_`race'.dta
			}
  }
  g adj = 1
 foreach out in preterm low_bw sga  {
 	 		foreach race in White Black Hispanic {
append using  tmp/`out'_dydxintent1_`race'.dta
			}
  }
  replace adj = 0 if adj ==. 
  	g Race = 1 if var == "All"
	replace Race = 2 if var == "White"
	replace Race = 3 if var == "Black" 
	replace Race = 4 if var == "Hispanic"
	label define race 1 "All" 2 "White" 3 "Black" 4 "Hispanic"
	label values Race race 
	
	
    replace coef = coef*100
	replace stderr = stderr *100
  replace low95 = low95*100
  replace hi95 = hi95*100
replace Race = Race-.30 if outcome == "low_bw" & adj ==0
replace Race = Race-.25 if outcome == "low_bw" & adj ==1
replace Race = Race+.30 if outcome == "sga" & adj ==0
replace Race = Race+.25 if outcome == "sga" & adj ==1
replace Race = Race-.05 if outcome == "preterm" & adj ==0
replace Race = Race+.05 if outcome == "preterm" & adj ==1
twoway (rcap low95 hi95 Race, lc(gs10)) ///
		(scatter coef Race if outcome =="low_bw" & adj ==0, msize(large) mcolor(black)) ///
		(scatter coef Race if outcome =="preterm" & adj ==0, msize(large) msym(square) mcolor(black)) ///
		(scatter coef Race if  outcome =="sga"  & adj ==0, msize(large) msym(triangle) mcolor(black)) ///
		(scatter coef Race if outcome =="low_bw" & adj ==1, msize(large)  mcolor(gs10%20)) ///
		(scatter coef Race if outcome =="preterm" & adj ==1, msize(large) msym(square) mcolor(gs10%20)) ///
		(scatter coef Race if  outcome =="sga"  & adj ==1, msize(large) msym(triangle)  mcolor(gs10%20) ) ///
		, title("") xtitle("") yline(0) ylabel(, nogrid) ///
		xlabel(2  "White" 3 "Black" 4 "Hispanic", nogrid labsize(medlarge)) xsc(r(1.5 4.5)) ///
		ylabel(-1(1)3) ysc(r(-1.8 3)) ///
		legend(order(2 "LBW - Unadjusted" 3 "Preterm - Unadjusted" 4 "SGA - Unadjusted" 5 "LBW - Adjusted" 6 "Preterm - Adjusted" 7 "SGA - Adjusted") pos(6) r(2))  ///
		ytitle("Percentage Point Difference")	name(dydx_adj, replace) 
		graph export "fig1.png", replace	

		keep outcome var coef stderr adj N
		order outcome var coef stderr
		ren outcome Outcome
		ren var Race
		
		replace Outcome = "Preterm" if Outcome == "preterm"
		replace Outcome = "SGA" if Outcome == "sga"
		 replace Outcome = "LBW" if Outcome == "low_bw"
		 g Sig = "*" if coef - 2.40*stderr >0

		 reshape wide coef stderr Sig, i(Outcome Race) j(adj) 
		 sort Race Outcome
		 drop Sig*
		  dataout, save("fig1") tex replace  auto(2)

*****************************************
****************Figure 2*****************
*****************************************

 	use "data_`date'", clear
 foreach out in preterm low_bw sga {
 foreach race in White Black Hispanic {
svy: logit `out' i.preg_intent if `race' ==1
margins, dydx(preg_intent) post
regsave using tmp/categorical_`out'_`race'.dta, replace 
 }
 }


 foreach out in preterm low_bw sga  {
 foreach race in White Black Hispanic {

	
use tmp/categorical_`out'_`race'.dta, clear

drop if var == "1b.preg_intent"
		replace var = "Later" if var == "2.preg_intent"
	replace var = "Unwanted" if var == "3.preg_intent"
	replace var = "Unsure" if var == "4.preg_intent"
	
	
	
	g outcome = "`out'"
	g race = "`race'"
	
	g low95 = coef - 2.40*stderr
	g hi95 = coef + 2.40*stderr
	
	replace coef = coef*100
	replace stderr = stderr*100
  replace low95 = low95*100
  replace hi95 = hi95*100
	
	encode var, g(Intention)
	replace Intention = Intention + .15 if race == "Hispanic"
	replace Intention = Intention - .15 if race == "White"
save tmp/categorical_`out'_`race'.dta, replace
	}
 }
 
 
 
 ************************
 *GRAPHING FIGURE 2
 ************************
clear
 foreach out in preterm low_bw sga  {
 foreach race in White Black Hispanic {

	
append using tmp/categorical_`out'_`race'.dta
	}
 }

set scheme stcolor, permanently

drop Intention
encode var, g(Intention)
replace Intention = Intention - .15 if outcome == "low_bw"
replace Intention = Intention + .15 if outcome == "sga"

 foreach race in White  {
 twoway (rcap low95 hi95 Intention if  race == "`race'", lc(black)) ///
		(scatter coef Intention if outcome == "low_bw" & race == "`race'", msize(large) mcolor(black)) ///
		(scatter coef Intention if outcome == "preterm" & race == "`race'", msize(large) msym(square) mcolor(black)) ///
		(scatter coef Intention if outcome == "sga" & race == "`race'", msize(large) msym(triangle) mcolor(black)) , ///
		name(`race'_cat, replace) title("`race'", size(large)) yline(0) ///
		xlabel(1 "Wanted Later" 2 "Unsure" 3 "Unwanted", nogrid) ylabel(,nogrid) xtitle("") ytitle("Percentage Point Difference in Outcome" "with Pregnancies wanted Then or Sooner") ///
		legend(order(2 "LBW" 3 "Preterm" 4 "SGA") r(1))
 }
	 
	  foreach race in  Black Hispanic {
 twoway (rcap low95 hi95 Intention if  race == "`race'", lc(black)) ///
		(scatter coef Intention if outcome == "low_bw" & race == "`race'", msize(large) mcolor(black)) ///
		(scatter coef Intention if outcome == "preterm" & race == "`race'", msize(large) msym(square) mcolor(black)) ///
		(scatter coef Intention if outcome == "sga" & race == "`race'", msize(large) msym(triangle) mcolor(black)) , ///
		name(`race'_cat, replace) title("`race'", size(large)) yline(0) ///
		xlabel(1 "Wanted Later" 2 "Unsure" 3 "Unwanted", nogrid) ylabel(,nogrid) xtitle("") ytitle(" " " ") ///
		legend(order(2 "LBW" 3 "Preterm" 4 "SGA") r(1))
 }
	 
		grc1leg White_cat Black_cat Hispanic_cat,  r(1) ycommon

	graph export "fig2.png", replace 
	
	
	*In tabular format
clear
 foreach out in preterm low_bw sga  {
 foreach race in White Black Hispanic {

	
append using tmp/categorical_`out'_`race'.dta
	}
 }
*		keep outcome var coef stderr N race
		order outcome var coef stderr
		ren outcome Outcome
		ren var Intention
		ren race Race
		
		replace Outcome = "Preterm" if Outcome == "preterm"
		replace Outcome = "SGA" if Outcome == "sga"
		 replace Outcome = "LBW" if Outcome == "low_bw"
		 g Sig = "*" if coef - 2.40*stderr >0
drop Sig
		 
		 sort Race Outcome Intention
		  dataout, save("fig2") tex replace auto(2)

	
		
**************************************
******Counterfactuals - Table 3*******
**************************************
use "data_`date'", clear  

svyset id [pweight=wtanal], strata(sud_nest) fpc(totcnt)  singleunit(certainty)

 
 *foreach out in preterm low_bw sga {
*svy: logit `out'  unintended##mat_race_hisp  
*est sto m1
*margins, over(mat_race_hisp) post
*regsave using tmp/`out'_observed.dta, replace
*est restore m1
*margins, over(mat_race_hisp) post at(unintended ==0)
*regsave using tmp/`out'_allwanted.dta, replace
* }
 
 foreach out in preterm low_bw sga {
svy: logit `out'  unintended##mat_race_hisp  
margins, over(mat_race_hisp) post
regsave using tmp/`out'_observed.dta, replace
svy: logit `out'  unintended##mat_race_hisp  if unintended ==0
margins, over(mat_race_hisp) post
regsave using tmp/`out'_allwanted.dta, replace
 }
 
 foreach out in preterm low_bw sga  {
 	foreach mod in observed allwanted {
use tmp/`out'_`mod'.dta, clear


	replace var = "White" if var == "1bn.mat_race_hisp"
	replace var = "Hispanic" if var == "2.mat_race_hisp"
	replace var = "Black" if var == "3.mat_race_hisp"
	replace var = "All" if var == "_cons"

	g race = 1 if var == "All"
	replace race = 2 if var == "White"
	replace race = 3 if var == "Black" 
	replace race = 4 if var == "Hispanic"
	label define race 1 "All" 2 "White" 3 "Black" 4 "Hispanic"
	label values race race 
	
	g outcome = "`out'"
	g model = "`mod'"
	
	g Race = race 
	replace Race = race+.15 if model == "allwanted"
	replace Race = race -.15 if model == "observed"
	label values Race race
	
	g low95 = coef - 2.40*stderr
	g hi95 = coef + 2.40*stderr

save tmp/predicted_`out'_`mod'.dta, replace
	}
 }


******
*In table format
******
use tmp/predicted_low_bw_observed.dta, clear
append using tmp/predicted_low_bw_allwanted.dta
append using  tmp/predicted_preterm_observed.dta
append using tmp/predicted_preterm_allwanted.dta
append using  tmp/predicted_sga_observed.dta
append using tmp/predicted_sga_allwanted.dta

foreach i in  coef stderr low95 hi95 {
	replace `i' = `i'*100
}

drop Race race low hi N

g counterfactual = (model == "allwanted")
drop model

reshape wide coef stderr, i(var outcome) j(counterfactual)

g diff = coef1 -coef0

g race = 1 if var == "All"
replace race = 2 if var == "White"
replace race = 3 if var == "Black"
replace race = 4 if var == "Hispanic"

g pct_diff = 100*diff/coef0
g negrace = race*-1
sort  outcome race
g srt = _n
g top = 0
g label = .2

g coef0_rnd = round(coef0, .1)
g coef1_rnd = round(coef1, .1)

preserve
drop if var == "All"
keep var outcome coef0 coef1  diff
sort outcome var
 dataout, save("output") tex replace  dec(2)
restore	
	
	
	
	****************************
	*Predicting unintended
	
 	use "data_`date'", clear
	
label var medicaid "Medicaid"
label define medicaid 0 "Other Payment" 1 "Medicaid", replace
label values medicaid medicaid
label var married "Married"
label define married 0 "Not Married" 1 "Married", replace
label values married married
label define age 1 "<20" 2 "20-24" 3 "25-29" 4 "30+", replace
label values mat_age_cat age

 foreach race in White Black Hispanic {
svy: logit unintended  medicaid i.mat_ed_cat i.mat_age_cat  if `race' ==1, coeflegend
est sto `race'
 }
 
		coefplot White Black Hispanic, drop(_cons) xline(0) omitted baselevels
		graph display, xsize(8) ysize(12)
	graph export "figA1.png", replace	
	
	
	
	*************************
	*For REviewer using alternative measure of SGA
	* First, convert gestational age from days to weeks
	use "data_`date'", clear  

gen gest_weeks = gest_wk_naphsis / 7

* Round gestational age in weeks to nearest integer for grouping
gen gest_weeks_rounded = round(gest_weeks)

* Calculate 10th percentile of birth weight for each gestational age in weeks
bysort gest_weeks_rounded sex: egen p10_weight = pctile(gram_naphsis), p(10)

* Create SGA indicator: 1 if birth weight < 10th percentile for GA, 0 otherwise
bys year: gen sga_alt = (gram_naphsis < p10_weight)

* Label the variable
label variable sga_alt "Small for gestational age (birth weight <10th percentile for GA)"
	tab sga sga_alt
	
 foreach out in sga sga_alt {
 foreach race in White Black Hispanic {
svy: logit `out' i.preg_intent if `race' ==1
margins, dydx(preg_intent) post
regsave using tmp/reg`out'_`race'_unadj.dta, replace ci level(98.33)

qui svy: logit `out' i.preg_intent if `race' ==1, or
regsave using tmp/`out'_`race'_unadj.dta, replace rtable ci level(98.33)
 }
 }


 foreach out in sga sga_alt {
 foreach race in White Black Hispanic {
 	foreach mod in unadj {
		foreach reg in "" reg {

	
use tmp/`reg'`out'_`race'_`mod'.dta, clear

drop in 1/1
drop if var == "`out':_cons"
	replace var = "Later" if var == "`out':2.preg_intent"
	replace var = "Unwanted" if var == "`out':3.preg_intent"
	replace var = "Unsure" if var == "`out':4.preg_intent"
	
		replace var = "Later" if var == "2.preg_intent"
	replace var = "Unwanted" if var == "3.preg_intent"
	replace var = "Unsure" if var == "4.preg_intent"
	
	drop if var == "_cons"
	
	
	g outcome = "`out'"
	g race = "`race'"
	g model = "`mod'"
	
	encode var, g(Intention)
	replace Intention = Intention + .15 if race == "Hispanic"
	replace Intention = Intention - .15 if race == "White"
save tmp/`reg'`out'_`race'_`mod'_v1.dta, replace
	}
 }
 }
 }
 
 ************
 *GRAPHING
 ************
clear
 foreach out in  sga sga_alt {
 foreach race in White Black Hispanic {
 	foreach mod in unadj  {

	
append using tmp/`out'_`race'_`mod'_v1.dta
	}
 }
 }
 g reg = 0
 
  foreach out in  sga_alt sga  {
 foreach race in White Black Hispanic {
 	foreach mod in unadj  {

	
append using tmp/reg`out'_`race'_`mod'_v1.dta
	}
 }
 }
 replace reg = 1 if reg ==.
 
	
	 foreach i in  unadj {
preserve
keep if reg == 1 

 twoway (rcap ci_lower ci_upper Intention if outcome == "sga" & (race == "White" | race == "Black" | race == "Hispanic") & mod == "`i'", lc(black)) ///
		(scatter coef Intention if outcome == "sga" & race == "White" & mod == "`i'", msize(large)) ///
		(scatter coef Intention if outcome == "sga" & race == "Black" & mod == "`i'", msize(large)) ///
		(scatter coef Intention if outcome == "sga" & race == "Hispanic" & mod == "`i'", msize(large)) , ///
		name(sga_`i', replace)  title("SGA", size(large)) yline(0) ///
		xlabel(1 "Wanted Later" 2 "Unsure" 3 "Unwanted", nogrid) ylabel(,nogrid) xtitle("") ytitle({&Delta} Pred. Prob.)  ///
		legend(order(2 "White" 3 "Black" 4 "Hispanic") r(1))			
		
 twoway (rcap ci_lower ci_upper Intention if outcome == "sga_alt" & (race == "White" | race == "Black" | race == "Hispanic") & mod == "`i'", lc(black)) ///
		(scatter coef Intention if outcome == "sga_alt" & race == "White" & mod == "`i'", msize(large)) ///
		(scatter coef Intention if outcome == "sga_alt" & race == "Black" & mod == "`i'", msize(large)) ///
		(scatter coef Intention if outcome == "sga_alt" & race == "Hispanic" & mod == "`i'", msize(large)) , ///
		name(sga_alt_`i', replace)  title("Alternative SGA", size(large)) yline(0) ///
		xlabel(1 "Wanted Later" 2 "Unsure" 3 "Unwanted", nogrid) ylabel(,nogrid) xtitle("") ytitle({&Delta} Pred. Prob.)  ///
		legend(order(2 "White" 3 "Black" 4 "Hispanic") r(1))		

		restore
		}
		
	grc1leg sga_unadj sga_alt_unadj, c(1) title("Predicted Probability")
	graph display, xsize(8) ysize(12) name(reg1_alt, replace)
	graph export "fig1_alt.png", replace	

