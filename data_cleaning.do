***Data Cleaning File for PRAMS Wave 7***

use "PRAMS_Wave7_data_file", clear

*Label for yes/no responses
label def yesno 0 "No" 1 "Yes", replace

*Encode state variable
encode(state),gen(state_num)

*Characteristic/demographic variables
global demographics "mat_age_cat married birth_num mat_race_hisp medicaid_del medicaid_pc mat_ed_hs mat_age_conc smoke_3mb_cat medicaid_pre insure_pre drink_3mb gest_dbt hyptension mat_wic_preg depression_pre vitamin_1mb"


*Convert variables to lower case
rename *, lower

**********************************************************
**********************************************************
* Macros
**********************************************************
**********************************************************
global why mind time get side ster husb oth //why's changed
global whypp nsex preg want husb inft pay pnow oth
global controls_biv mat_age racehisp mat_ed_cat married medicaid_d  parous intended sure_late pnc_late

**********************************************************
**********************************************************
* Examining and Cleaning Demographics & Standard Vars
* Year, Marital Status, Mat. Age, Mat. Ed, Mat Race, Mat Ethnicity, Income
**********************************************************
**********************************************************

** Year **
	tab yy4_dob, missing
	clonevar year = yy4_dob



** Pregnancy Intention--variable is now pgintent, found later on
*numlabel FEEL_PG, add
*numlabel PGINTENT, add
*label define intended 0 "Not Intended" 1 "Intended" 



*The post-2012 question includes a 5th response for "was not sure" SK codes as unintended
clonevar pgintent_post_2012 = pgintent
recode pgintent_post_2012 (1=0) (4=0) (5=0) (3=1) (2=1)
label values pgintent_post_2012 intended 

/*
*Delivery paid by medicaid
gen medicaid_d=.
replace medicaid_d=0 if insmed==1
replace medicaid_d=1 if insmed==2
label values medicaid_d yesno
*/

*******************************
*******************************
****The following section generates code to look 
****at postpartum consequences of low PS
****Is low PS assocaited with timing of preg recognition and/or first prenatal care visit
***********************


*How many weeks or months pregnant were you when you were sure you were pregnant?
*	Variable no longer available in current data, and there is no variable that is similar according to the codebook.
/*
tab sure_wks
*drop implausible values
gen sure_wks_recode = sure_wks
replace sure_wks_recode=. if sure_wks>40.5
*Final variable
*hist sure_weeks
*/

*How many weeks or months pregnant were you when you had your first vist for prenatal care?
* coding no prenatal care (99) as 40 weeks as well as anything over 40 weeks
tab pnc_wks
gen pnc_wks_recode = pnc_wks
recode pnc_wks_recode (40/172=40)

*Create dichotomous variables for early recognition and early pnc
* 2/6/19: early pregnancy recognition is < 7 weeks (https://onlinelibrary.wiley.com/doi/full/10.1111/j.1523-536X.2009.00376.x)
*	Variable for early recognition of pregnancy no longer available in current data, and there is no variable that is similar according to the codebook.
/*
gen sure_early=.
replace sure_early=1 if sure_wks_recode<=6
replace sure_early=0 if sure_wks_recode>7 & sure_wks_recode<41
label values sure_early yesno
*/

gen pnc_early=.
replace pnc_early=1 if pnc_wks_recode<14
replace pnc_early=0 if pnc_wks_recode>=14 & pnc_wks_recode<41
label values pnc_early yesno

*Create a composite measure of both early pregnancy recognition and early prenatal care similar
* to what Laura and Kathryn did: https://link.springer.com/article/10.1007/s13524-014-0359-9
*	Variable for early recognition of pregnancy no longer available in current data, and there is no variable that is similar according to the codebook/dataset.
/*
gen both_early=.
replace both_early=0 if sure_early==0 | pnc_early==0
replace both_early=1 if sure_early==1 & pnc_early==1
replace both_early=. if missing(sure_early) | missing(pnc_early)
label values both_early yesno
*/


**********************************************************
**********************************************************
* Examining and Cleaning Reasons Unprotected Sex
* Questions are: were you trying to get pregnant? If no, doing anything to prevent? If no, check all for reasons.
**********************************************************
**********************************************************

* When you got pregnant with your new baby, were you trying to get pregnant? phase 4 onward. 
/*
	recode preg_try (1=0) (2=1) 
	label values preg_try yesno
	*check
	tab preg_try
*/
*	above variable no longer exists, we have a couple options: 
		*pre_kids_raw (which measures pre-pregnancy, if respondent wants to have kids, though it doesn't specify trying to get pregnant for the current pregnancy).
		*pgintent (which measures pregnancy intentions which is also used later on)	
		*pre_prbc_raw (which measures if mom was on birt control pre-pregnancy)
	*Using both vars to create preg_try, if respondent wanted to have kids and 
	tab pre_kids_raw , mis 
	recode pre_kids_raw (1=0) (2=1)
	label values pre_kids_raw yesno
	*check
	tab pre_kids_raw , mis 
	*31% missing
	
	tab pre_prbc_raw , mis 
	recode pre_prbc_raw (1=0) (2=1)
	label values pre_prbc_raw yesno
	tab pre_prbc_raw , mis 
	
	tab pgintent , mis 
	label define pgintent 1 "Later" 2 "Sooner" 3 "Then" 4 "Unwanted" 5 "Unsure"
	label values pgintent pgintent
	tab pgintent , mis 
	
	*1=not on BC, wanted pregnancy then, and wanted kids 
	gen preg_try = .
	replace preg_try = 1 if pre_kids_raw ==1 & pre_prbc_raw ==0 & pgintent ==3
	replace preg_try = 0 if pre_kids_raw ==0 | pre_prbc_raw ==1 | (pgintent !=3 & pgintent !=.)
	label values preg_try yesno
	tab preg_try , mis
	
	
	
*Birth control binary 
* Note: the question changed between phase 3 and phase 4. This dramatically changed the marginals. Going to only use phase 4 onward. 
*	Note (1/10/24): Current dataset only has phase 8, now called pre_prbc_raw--pre pregnancy, birth control to prevent pregnancy 
	recode pre_prbc_raw(1=0)(2=1), gen(bc_when4)
	label values bc_when4 yesno
	*check
	tab bc_when4 , mis

* Why not use BC? 
/* Note: There are six answers and it's check all that apply of these six: want pregnancy, pregnant now, tubes tied/blocked, didnt want to use, side effects, abstinence, husband/partner didnt want to, cant pay, other
didn't mind, thought couldn't get pregnant at time, side effects, problems gettting
Now using phase 8 only, variable names changed from previous phases.
Variables below are in response to the following P8 question: "What are your reasons or your husband's or partner's reasons for not doing anything to keep from getting
pregnant now? Check ALL that apply"
*/

tab1 bcb_oth_raw bcb_pay_raw bcb_husb_raw bcb_nsex_raw bcb_side_raw bcb_want_raw bcb_tube_raw bcb_pnow_raw bcb_preg_raw , mis

/*
Two approaches below: 
	1: to keep variable names consistent, I am trying to match current vars/responses to previous ones. They dont match perfectly though.
	2: use reponses from current phase as is
*/


foreach y in bcb_preg_raw bcb_pnow_raw bcb_tube_raw bcb_want_raw bcb_side_raw bcb_nsex_raw bcb_husb_raw bcb_pay_raw bcb_oth_raw {
	recode `y' (1=0) 
	recode `y' (2=1) 
	label values `y' yesno
	tab `y' , mis
}

/*
Need to fill these in, but they dont map on perfectly
gen nbc_mind = //didnt mind pregnancy
gen nbc_time = //couldnt at time
gen nbc_get = //couldnt get
*/
gen nbc_side = bcb_side_raw //side effects
gen nbc_ster = bcb_tube_raw //sterile 
gen nbc_husb = bcb_husb_raw //husband/partner didnt want
gen nbc_oth = bcb_oth_raw //other
gen nbc_why = bcb_what_raw //other, specified


****Brought this macro down here because these variables are different from previous phases 
global why mind time get side ster husb oth
global whybc preg_raw pnow_raw tube_raw want_raw side_raw nsex_raw husb_raw pay_raw oth_raw
	

	
* want to graph the % responses for each year
egen tag_year = tag(year)

/* This is for variables with prefix nbc_ (adapted to previous phases)
foreach y in `why' {
	egen `y'_mean = mean(`y'), by (year)
	}
*/

*For variables with prefix bcb_ (P8 unchanged)
foreach y in `why' {
	egen `y'_mean = mean(`y'), by (year)
	}
	

****Create low perceived susceptability measure
/* Using pre-P8 measures--dont have an exact match for time ("couldnt at the time") so I used abstinence (might want to change that though).
gen lowps=.
replace lowps=1 if nbc_time==1 | nbc_ster==1
replace lowps=0 if nbc_time==0 & nbc_ster==0
label define lowps 0 "non-low PS" 1 "low PS"
label values lowps lowps
*/
gen lowps=.
replace lowps=1 if bcb_nsex_raw==1 | bcb_tube_raw==1
replace lowps=0 if bcb_nsex_raw==0 & bcb_tube_raw==0
label define lowps 0 "non-low PS" 1 "low PS"
label values lowps lowps
*bcb_nsex_raw=abstinence, bcb_tube_raw=tubes tied/blocked


********************************************************************************
** Intentions variables
********************************************************************************

/* Method 1: Kost Lindberg (2015) have four categories of intention: Intended, Mistime <2 Years,
Mistimed 2+ Years, and Unwanted; PRAMS data also has the "Unsure" catgory
*/
	
tab pgintent, missing
/* pg_wait variable not available in P8 dataset, so this variable will be recoded into similar categories 
gen preg_intent = .
replace preg_intent = 1 if pgintent == 2 | pgintent == 3 // Wanted preg then or sooner
replace preg_intent = 2 if pgintent == 1 & (pgwait == 1 | pgwait == 2) // Mistimed <2 years
replace preg_intent = 3 if pgintent == 1 & (pgwait == 3 | pgwait == 4 | pgwait == 5) // 	Mistimed 2+ years
replace preg_intent = 4 if pgintent == 4 // Unwanted
replace preg_intent = 5 if pgintent == 5 // Unsure
replace preg_intent = . if pgintent == .b
label def preg_intent 1 "Intended" 2 "Mistimed $<$2 years" 3 "Mistimed 2+ years" 4 "Unwanted" 5 "Unsure"
label val preg_intent preg_intent
label var preg_intent "Pregnancy Intention"
*/

recode pgintent (2/3=1 "Then/Sooner") (1=2 "Later") (4=3 "Unwanted") (5=4 "Unsure") , gen(preg_intent)
tab pgintent preg_intent , mis


/* This is from previous versions of code--might revisit
Method 2: Another way to classify intendedness:
Trying (Q14 Yes) 
Contraceptive failure (Q14 No. Q15 Yes)
Ambivalent (Q14 No; Q15 No; Q16 Didn't mind (checked))
Not Trying Other (Q14 No; Q15 No; Q16 Didn't endorse didn't mind (unchecked))



****************************
**************************** Once there is a suitable replacement for nbc_mind this will be able to run with a few tweaks to "intnetion" because pgintent cant be disaggregated into mistimed >2 years/2+ years (there is no comparable pgwait variable)
****************************

*Step 1: clone and recode values of the variables used to construct question so 0=No and 1=Yes
foreach var in preg_try bc_when4 nbc_mind {
	clonevar mat_`var' = `var'
	recode mat_`var' (2=1) (1=0)
	label val mat_`var' yesno
}

*Step 2: construct new variable
gen preg_trying = .
replace preg_trying = 1 if mat_preg_try == 1 // Trying to get preg
replace preg_trying = 2 if (mat_preg_try == 0 & mat_bc_when4 == 1) // Contraceptive failure - Not trying, birth control failed
replace preg_trying = 3 if (mat_preg_try == 0 & mat_bc_when4 == 0 & mat_nbc_mind == 1) // Ambivilent - Not trying, no birth control, didn't mind if preg
replace preg_trying = 4 if (mat_preg_try == 0 & mat_bc_when4 == 0 & mat_nbc_mind == 0) // Not trying - other reason for not doing anything

label def preg_trying 1 "Trying to get pregnant" 2 "Contraceptive failure" 3 "Ambivalent" 4 "Not Trying Other"
label val preg_trying preg_trying
label var preg_trying "Pregnancy intention (alt method)"

/* Method 3: Our own classification of intendedness using the two intentions variables above. It uses the values of both responses to get at the clearest signal a women is sending about her pregnancy intentions.
Intended
Unintended
Unsure 
*/

gen intention = .
replace intention = 1 if preg_intent == 1 & preg_trying == 1 // Intended + Trying
replace intention = 2 if ((preg_intent == 2 | preg_intent == 3 | preg_intent == 4) & preg_trying == 2) // Unintended--Contraceptive failure AND (Mistimed or Unwanted)
replace intention = 2 if ((preg_intent == 2 | preg_intent == 3 | preg_intent == 4) & preg_trying == 4) // Unintended--Not trying AND (Mistimed or Unwanted)
replace intention = 2 if (preg_intent == 4 & preg_trying == .) // Unintended--Unwanted and missing on trying
replace intention = 3 if ((preg_intent == 2 | preg_intent == 3 | preg_intent == 4 | preg_intent == 5 | preg_intent ==.) & preg_trying == 1) // Unsure--Trying AND (Mistimed, Unwanted, Unsure, or missing on intention)
replace intention = 3 if preg_trying == 3 // Unsure--Ambivalent 
replace intention = 3 if ((preg_intent == 1 | preg_intent == 5) & preg_trying == 2) // Unsure--Contraceptive failure AND (Intended or Unsure)
replace intention = 3 if (preg_intent == 1  & (preg_trying == 4 | preg_trying == .)) // Unsure--Intended AND (Not trying or missing on trying)
replace intention = 3 if (preg_intent == 5  & (preg_trying == 4 | preg_trying == .)) // Unsure--Unsure AND (Not trying or missing on trying)

label def intention 1 "Intended" 2 "Unintended" 3 "Unsure"
label val intention intention
label var intention "Pregnancy intention"
*/





********************************************************************************
** Demographic and characteristic variables
********************************************************************************

// Maternal age--there were two different versions of recoding this. Moved them to be together.
** Maternal Age: 1: <17, 2: 18-19, 3: 20-24, 4: 25-29, 5: 30-34, 6:35-39, 7: 40+ **
	tab mat_age_naphsis, missing
	rename mat_age_naphsis mat_age
	
** Note: KL examines women aged 20-44. This variable includes younger than 20 (=1) and 40+
tab mat_age, missing
gen mat_age_cat = .
replace mat_age_cat = 1 if mat_age == 1 | mat_age == 2 // <=19
replace mat_age_cat = 2 if mat_age == 3 // 20-24
replace mat_age_cat = 3 if mat_age == 4 // 25-29
replace mat_age_cat = 4 if mat_age == 5 | mat_age == 6 |mat_age == 7 // 30=<
replace mat_age_cat = . if mat_age == .u

label var mat_age_cat "Maternal age grouped (KL)"
label def mat_age_KL 1 "$<$=19" 2 "20-24" 3 "25-29" 4 "30=$<$"
label val mat_age_cat mat_age_KL




// Marital status--there were two different versions of recoding this. Moved them to be together.
** Note: no cohabitation, just married and other
	tab married, missing
	replace married=0 if married==2
	label define married 0 "not married" 1 "married"
	label values married married

tab married, missing 
recode married (2=0), gen(mat_married)

label var mat_married "Married"
label def mat_married 0 "Not Married" 1 "Married"
label val mat_married mat_married




// Birth order
** Nulliparous - making binary**
	tab pre_lb_naphsis, missing 
	gen parous = .
	replace parous = 0 if pre_lb_naphsis == 0
	replace parous = 1 if pre_lb_naphsis > 0 & !missing(pre_lb_naphsis)
	label values parous yesno
	* check
	tab pre_lb_naphsis parous, m

* Create new variable to indicate birth number for moms from var previous live births
tab pre_lb_naphsis, missing
gen birth_num = .
replace birth_num = 1 if pre_lb_naphsis == 0 // First birth (no previous live births)
replace birth_num = 2 if pre_lb_naphsis == 1 // Second birth (one previous live birth)
replace birth_num = 3 if pre_lb_naphsis == 2 | pre_lb_naphsis == 3 | ///
		pre_lb_naphsis == 4 // Third birth (two previous live births)

label var birth_num "Birth order"
label def birth_num 1 "First birth" 2 "Second birth" 3 "Third Birth or Higher"
label val birth_num birth_num





// Maternal race--there were two different versions of recoding this. Moved them to be together.
	tab mat_race, missing
	* Creating race categories of white, black, asian, NA, Other * 
	label define race 1 "White" 2 "Black" 3 "Asian" 4 "NA" 5 "Other"
	gen mat_race_5 = .
	label values mat_race_5 race
	* white -> white
	replace mat_race_5 = 1 if mat_race == 2
	* black -> black
	replace mat_race_5 = 2 if mat_race == 3
	* oth asian, chinese, japanese, filipino -> asian
	replace mat_race_5 = 3 if mat_race == 1 | mat_race == 5 | mat_race == 6 | mat_race == 7
	* American Indian, Hawaiian, AK Native --> NA
	replace mat_race_5 = 4 if mat_race == 4 | mat_race == 8 | mat_race == 10
	* Other, Mixed race -> Other
	replace mat_race_5 = 5 if mat_race == 9 | mat_race == 11 
	* check 
	tab mat_race mat_race_5
	
** Maternal Ethnicity. Yes/No Hispanic. 
	tab hispanic year, col missing
	* Note that significant missing until 1996 when phase 3 begins
	recode hispanic (1=0) (2=1)
	label values hispanic yesno
	
** Combined race/ethnicity variable
	gen racehisp=mat_race_5
	replace racehisp=0 if hispanic==1
	replace racehisp=3 if racehisp>=3 & racehisp!=. 
	label define racehisp 0 "Hispanic" 1 "White" 2 "Black" 3 "Other"
	label values racehisp racehisp
	tab racehisp , mis
	tab mat_race_5 hispanic , mis

* hisp_bc 1=yes 2=no
tab mat_race, missing
tab hisp_bc, missing
generate mat_race_hisp = .
replace mat_race_hisp = 1 if mat_race == 2 & hisp_bc == 2 // White, not hispanic
replace mat_race_hisp = 2 if hisp_bc == 1 // Hispanic
replace mat_race_hisp = 3 if mat_race == 3 & hisp_bc == 2 // Black, not hispanic
replace mat_race_hisp = 4 if ((mat_race >= 4 & mat_race <= 11) | mat_race == 1) & hisp_bc == 2 // Other, not hispanic
replace mat_race_hisp = . if mat_race == .u
replace mat_race_hisp = . if hisp_bc == .u

label def mat_race_cat 1 "White NH" 2 "Hispanic" 3 "Black NH" 4 "Other NH" 
label val mat_race_hisp mat_race_cat
label var mat_race_hisp "Maternal race including Hispanic"




**Mothers education --there were two different versions of recoding this. Moved them to be together.

** Maternal Education. **  1: 0-8 yrs, 2: 9-11 yrs, 3: 12 yrs, 4: 13-15 yrs, 5: >=16 yrs
** Note: the edcuational level of the respondent's mother was not measured
	tab mat_ed, missing
	* Year groupings --> Categorical
	gen mat_ed_cat = mat_ed
	recode mat_ed_cat (2=1) (3=2) (4=3) (5=4)
	label define mat_ed_cat 1 "LTHS" 2 "HS" 3 "Some College" 4 "College +"
	label values mat_ed_cat mat_ed_cat

	* check
	tab mat_ed mat_ed_cat

// High school graduate
tab mat_ed, missing
gen mat_ed_hs = . 
replace mat_ed_hs = 0 if mat_ed == 1 | mat_ed == 2
replace mat_ed_hs = 1 if mat_ed == 3 | mat_ed == 4 | mat_ed == 5

label def mat_ed_hs 0 "No HS Grad" 1 "HS Grad"
label val mat_ed_hs mat_ed_hs
label var mat_ed_hs "High School Graduate"
note mat_ed_hs: defining HS graduate as 12+ years of education, similar to Gemmill_Cowan_PRAMS_recode.do

// Education categorical variable
tab mat_ed, missing
tab mat_ed_cat , mis 




*Medicaid insurance 
recode insmed(2=1)(1=0)
recode pp_medic_raw(2=1)(1=0)
recode hi_medic(2=1)(1=0)

tab1 insmed pp_medic_raw hi_medic , mis
*all labeled "Insurance paid by--Medicaid" and different values for all

gen medicaid = .
replace medicaid = 1 if insmed ==1 | pp_medic_raw ==1 | hi_medic ==1
replace medicaid = 0 if insmed ==0 & pp_medic_raw ==0 & hi_medic ==0
label values medicaid yesno
label variable medicaid "Medicaid Collapsed"
tab medicaid , mis 
foreach y in insmed pp_medic_raw hi_medic {
	tab `y' medicaid , mis
}

// On Medicaid before pregnancy
* Note: PRAMS asks about the month before mom got pregnant
tab insmed, missing
*not clear that this is prepregnancy from the codebook or description but leaving it 
gen medicaid_pre  = insmed

label val medicaid_pre yesno
label var medicaid_pre "Medicaid insurance before preg"

// On other insurance before pregnancy
gen insure_pre = .
replace insure_pre = 0 if insnone == 2 | medicaid_pre == 1 // No insurance or Medicaid
replace insure_pre = 1 if insnone == 1 & medicaid_pre == 0 // Other insurance besides Medicaid

label def insure_pre 0 "Medicaid/None" 1 "Other insurance"
label val insure_pre insure_pre
label var insure_pre "Other insurance before preg"

/*
// Delivery paid for by Medicaid
* NOTE: really high rate of missing (~80%); found coding in Gemmill_Cowan_PRAMS_recode.do file
tab pd_medic, missing
gen medicaid_del = .
replace medicaid_del = 0 if pd_medic == 1 // No
replace medicaid_del = 1 if pd_medic == 2 // Yes
replace medicaid_del = . if pd_medic == . | pd_medic == .b

label val medicaid_del yesno
label var medicaid_del "Delivery paid by Medicaid"

// Prenatal care paid for by Medicaid
* NOTE: different var than KL, but the rate of missing is only ~1%
tab pp_medic, missing
gen medicaid_pc = .
replace medicaid_pc = 0 if pp_medic == 1 // No
replace medicaid_pc = 1 if pp_medic == 2 // Yes

label val medicaid_pc yesno
label var medicaid_pc "Prenatal Care Paid by Medicaid"

// Prenatal care paid for by Medicaid
* NOTE: different var than KL, but the rate of missing is only ~1%
tab pp_medic, missing
gen medicaid_pc = .
replace medicaid_pc = 0 if pp_medic == 1 // No
replace medicaid_pc = 1 if pp_medic == 2 // Yes

label val medicaid_pc yesno
label var medicaid_pc "Prenatal Care Paid by Medicaid"
*/


**Potential covariates for consequences work: prior preterm and lbw
gen prev_preterm=p_prterm
replace prev_preterm=0 if p_prterm==2
replace prev_preterm=0 if parous==1
label values prev_preterm yesno

*	Variable for previous LBW otucome no longer available in current data, and there is no variable that is similar according to the codebook/dataset.
/*
gen prev_lowbw=prev_lbw
replace prev_lowbw=0 if prev_lbw==1
replace prev_lowbw=1 if prev_lbw==2
replace prev_lowbw=0 if parous==1
label values prev_lowbw yesno
*/



// Mean age at conception
gen mat_age_est = (nest_yr-mdob_yr4)
label var mat_age_est "Mother's Age at Birth"
note mat_age: PRAMS data does not provide the mother's exact age, only the mother's year of birth; nest_yr is year of birth/survey year and mdob_yr4 is year of mother's birth; Rough estimation of mother's age at time of birth is BYOB - MYOB

gen mat_age_conc = (nest_yr-mdob_yr4)-1
label var mat_age_conc "Mother's Age at Conception"
note mat_age_conc: PRAMS data does not provide the mother's exact age, only the mother's year of birth; nest_yr is year of birth and mdob_yr4 is year of mother's birth; Rough estimation of mother's age at time of birth is BYOB - MYOB; Rough estiamte of age at conception is mother's age at baby's birth - 1


****************************************
** Additional characteristic variables 
** (Lindberg 2014)
*****************************************

// Cigarettes per day (in 3 months before pregnancy)
*smk2yrs 1=no 2=yes
tab smk6_3b, missing
gen smoke_3mb_cat = .
replace smoke_3mb_cat = 1 if smk6_3b == 7 | smk2yrs == 1 // No smoking
replace smoke_3mb_cat = 2 if smk6_3b == 4 | smk6_3b == 5 | smk6_3b == 6 // 1-10 
replace smoke_3mb_cat = 3 if smk6_3b == 1 | smk6_3b == 2 | smk6_3b == 3 // 11+

label def smoke_cat_lind 1 "0" 2 "1-10" 3 "11+"
label val smoke_3mb_cat smoke_cat_lind
label var smoke_3mb_cat "Cigarettes per day 3mb"

// Smoked before preg?
gen smoke_3mb_d = .
replace smoke_3mb_d = 0 if smoke_3mb_cat == 1
replace smoke_3mb_d = 1 if smoke_3mb_cat == 2 | smoke_3mb_cat == 3

label val smoke_3mb_d yesno
label var smoke_3mb_d "Smoked 3 months before?"

// Above FPL (in 12 months before baby was born)
* Do we want to code this if income has a high rate of missing (8%+)?


// Drinks per week (in 3 months before pregnancy)
* Lindberg 2014 uses categories 0, 1-6, 7+--P8 categorizes it as <1, 1-3, 4-7, 8-13, and 14+
* Coding "less than 1 drink a week" as 1-7
tab1 drk_2yrs drk8_3b_raw drk83b_a , mis
tab drk_2yrs drk8_3b_raw , mis
recode drk_2yrs(1=0)(2=1)
gen drink_3mb = .
replace drink_3mb = 1 if drk8_3b_raw == 6 | drk_2yrs == 0 // 0 - didn't drink then or last 2 years
replace drink_3mb = 2 if drk8_3b_raw == 5 | drk8_3b_raw == 4 | drk8_3b_raw == 3 // 1-7
replace drink_3mb = 3 if drk8_3b_raw == 1 | drk8_3b_raw == 2 // 8+

label def drink_3mb 1 "0" 2 "1-7" 3 "8+"
label val drink_3mb drink_3mb
label var drink_3mb "Drinks per week 3mb"
*check--22,056 people are missing or indicated not drinking 2 years prior but also indicated drinking 3 months prior to pregnancy 
tab drink_3mb drk8_3b_raw, mis
tab drink_3mb drk_2yrs , mis
tab drk_2yrs drk8_3b_raw , mis


*****************************************
** Additional characteristic variables (ours)
*****************************************

// Diabetes (gestational or chronic)
*Part 1: clean gestational diabetes and chronic diabetes
tab pg_gdb, missing
recode pg_gdb (1=0) (2=1), gen(gest_diabetes) 
label val gest_diabetes yesno
label var gest_diabetes "Gestational diabetes this pregnancy"

tab bpg_diab, missing
recode bpg_diab (1=0) (2=1), gen(diabetes_pre)
label val diabetes_pre yesno
label var diabetes_pre "Diabetes before pregnancy"

*Part 2: combine into one variable - diabetes ever
gen diabetes = .
replace diabetes = 0 if gest_diabetes == 0 | diabetes_pre == 0
replace diabetes = 1 if gest_diabetes == 1 | diabetes_pre == 1

label val diabetes yesno
label var diabetes "Diabetes at any time"

// Hypertension (from birth certificate or before pregnancy)
*Part 1: clean both variables
tab mm_hbp, missing
recode mm_hbp (2=0), gen(hypertension_bc)
label val hypertension_bc yesno
label var hypertension_bc "Hypertension"

tab bpg_hbp, missing
recode bpg_hbp (1=0) (2=1), gen(hypertension_pre)
label val hypertension_pre yesno
label var hypertension_pre "High blood pressure before pregnancy"

*Part 2: combine into one variable - hypertension ever
gen hypertension = .
replace hypertension = 0 if hypertension_pre == 0 | hypertension_bc == 0
replace hypertension = 1 if hypertension_pre == 1 | hypertension_bc == 1

label val hypertension yesno
label var hypertension "Hypertension at any time"

// WIC (during pregnancy)
* Note: there is a different variable (mat_wic) that identifies if a mother received WIC food during preg also
* wic_preg identifies if mom on WIC
tab mat_wic , mis
recode mat_wic(2=0), gen(mat_wic_preg)

label val mat_wic_preg yesno
label var mat_wic_preg "On WIC during pregnancy"

// Depression before pregnancy
tab bpg_deprs, missing
recode bpg_deprs (1=0) (2=1), gen(depression_pre)

label val depression_pre yesno
label var depression_pre "Depression before pregnancy"

// Took vitamins in month before pregnancy
* Note: recoding to binary variable
tab vitamin, missing
gen vitamin_1mb = .
replace vitamin_1mb = 0 if vitamin == 1
replace vitamin_1mb = 1 if vitamin == 2 | vitamin == 3 | vitamin == 4

label val vitamin_1mb yesno
label var vitamin_1mb "Took vitamin month before pregnancy"

//Delivery type (del_)
*NOTE: The variables seem to have contradictory coding. Look into further
local delivery del_vag del_1cs del_rcs del_forc del_vacm del_vcs
foreach var in `delivery' {
	clonevar mat_`var' = `var'
	recode mat_`var' (1=0) (2=1)
	label val mat_`var' yesno
}

local delivery del_vag del_1cs del_rcs del_forc del_vacm del_vcs
foreach var in `delivery' {
tab `var' mat_`var', missing
}

*There are observations coded as vaginal delivery = no and VBAC = yes. Recoding here to make it consistent
replace mat_del_vag = 1 if mat_del_vcs == 1

*There are observations coded as 1st c-section = yes and vaginal delivery = yes. Recoding here to make it consistent
replace mat_del_vag = 0 if mat_del_1cs == 1

**********************************************
** Stress events in 12 months before baby born
**********************************************

*Step 1: clone and recode values of the variables used to construct question so 0=No and 1=Yes

/* These variables do not exist in the current dataset
local stress strs_fm3 strs_dv3 strs_mov strshome strs_job strs_wrk strs_pay strs_awy strs_arg strs_pg strs_bil strs_jl3 strs_drg strs_dh3
foreach var in `stress' {
	clonevar temp_`var' = `var' 
	recode temp_`var' (1=0) (2=1)
	label val temp_`var' yesno
}

*Step 2: clean up the labels and variable names

	*Family member ill
	rename temp_strs_fm3 stress_fam_ill
	label var stress_fam_ill "Family member sick (stress)"
	tab strs_fm3 stress_fam_ill, m
	
	*Divorce or separation
	rename temp_strs_dv3 stress_divorce
	label var stress_divorce "Divorce or separated (stress)"
	tab strs_dv3 stress_divorce, m
	
	*Moved
	rename temp_strs_mov stress_moved
	label var stress_moved "Moved addresses (stress)"
	tab strs_mov stress_moved, m
	
	*Homeless
	rename temp_strshome stress_homeless
	label var stress_homeless "Homeless (stress)"
	tab strshome stress_homeless, m
	
	*Husband/partner lost job
	rename temp_strs_job stress_hsb_job
	label var stress_hsb_job "Husband/partner lost job (stress)"
	tab strs_job stress_hsb_job, m

	*Lost job
	rename temp_strs_wrk stress_job
	label var stress_job "Lost job (stress)"
	tab strs_wrk stress_job, m
	
	*Self or husband had cut in work
	rename temp_strs_pay stress_pay
	label var stress_pay "Cut in work/pay for self or husband (stress)"
	tab strs_pay stress_pay, m
	
	*Away from husband or partner (work related)
	rename temp_strs_awy stress_hsb_away
	label var stress_hsb_away "Away from husband/partner for work (stress)"
	tab strs_awy stress_hsb_away, m
	
	*Argued with husband or partner more 
	rename temp_strs_arg stress_argue
	label var stress_argue "Argued with husband/partner more (stress)"
	tab strs_arg stress_argue, m
	
	*Husband/partner did not want pregnancy
	rename temp_strs_pg stress_hsb_preg
	label var stress_hsb_preg "Husband/partner did not want pregnancy (stress)"
	tab strs_pg stress_hsb_preg, m
	
	*Problems paying bills
	rename temp_strs_bil stress_bill
	label var stress_bill "Problem paying bills (stress)"
	tab strs_bil stress_bill, m
	
	*Self or husband in jail
	rename temp_strs_jl3 stress_jail
	label var stress_jail "Self or husband/partner in jail (stress)"
	tab strs_jl3 stress_jail, m
	
	*Someone close had problem with drinking or drugs
	rename temp_strs_drg stress_drug
	label var stress_drug "Someone close had problem with drinking or drugs (stress)"
	tab strs_drg stress_drug, m
	
	*Someone close died
	rename temp_strs_dh3 stress_death
	label var stress_death "Someone close died (stress)"
	tab strs_dh3 stress_death, m
	
//Stress index - total number of stresses
clonevar stress_total = strs_tt3
label var stress_total "Total number of stress event"
*/

********************************************************************************
** Cleaning outcome variables
********************************************************************************

*****************************************
** Kost Lindberg 2015 outcome variables
*****************************************

/*
// Recognized pregnancy in first six weeks--not available in P8 dataset
*Note: very high rate of missing
tab sure_wks, missing
gen preg_sure_6wks = .
replace preg_sure_6wks = 0 if sure_wks > 6 & !missing(sure_wks) // No
replace preg_sure_6wks = 1 if sure_wks <= 6 & !missing(sure_wks) // Yes
replace preg_sure_6wks = . if sure_wks == . | sure_wks == .b

label val preg_sure_6wks yesno
label var preg_sure_6wks "Pregnancy Recognized in First Six Weeks"
*/

// Prenatal care in first trimester
tab pnc_1trm, missing
gen pc_1tri = .
replace pc_1tri = 0 if pnc_1trm == 2 | pnc_1trm == 3 // No
replace pc_1tri = 1 if pnc_1trm == 1 // Yes
replace pc_1tri = . if pnc_1trm == .

label val pc_1tri yesno
label var pc_1tri "Prenatal Care in First Trimester"

// Breast-fed (any length)
tab bf5ever, missing
gen breastfed = .
replace breastfed = 0 if bf5ever == 1 // No
replace breastfed = 1 if bf5ever == 2 // Yes
replace breastfed = . if bf5ever == .

label val breastfed yesno
label var breastfed "Breast-fed (any length)"

// Breast-fed exclusively for six months (proportion among those who breast-fed)
// Breast-fed for at least a year  (proportion among those who breast-fed)
*	Nothing was written for the above statements in the previous version of the code, but below are tabs of vars that might be useful for them:
tab1 bf5lngtu_raw bf5lngth_raw bf5lngtu bf5lngth bf5weeks , mis

// Preterm (KL defines as delivery at or before 36 weeks)
tab gest_wk_naphsis , mis
gen preterm = .
replace preterm = 0 if gest_wk_naphsis == 4 | gest_wk_naphsis == 5 // Not preterm
replace preterm = 1 if gest_wk_naphsis == 1 | gest_wk_naphsis == 2 | gest_wk_naphsis == 3 // Pretern
replace preterm = . if gest_wk_naphsis == .

label val preterm yesno
label var preterm "Preterm (at or before 36 weeks)"

// Low birth weight 
tab gram_naphsis, missing
gen low_bw = .
replace low_bw = 0 if gram_naphsis >= 2625 & !missing(gram_naphsis)
replace low_bw = 1 if gram_naphsis <= 2375 & gram_naphsis >= 125  & !missing(gram_naphsis)
replace low_bw = . if gram_naphsis == .

label val low_bw yesno
label var low_bw "Low Birth Weight"
note low_bw: KL classifies <=2500 grams as low birth weight, but PRAMS category cuts off at 2499; Coded <2500 as low birth weight

***********************************************
** Additional outcome variables (Lindberg 2014)
***********************************************

//Smoking variables
tab1 smk6_3b smk6_3l smk63b_a smk63l_a , mis

// Smoked in last trimester
tab smk63l_a, missing
recode smk63l_a (1=0) (2=1) , gen(smoke_3tri)
label val smoke_3tri yesno
label var smoke_3tri "Smoked in last trimester"


// Other cigarette smoke exposure
* unable to identify this variable in dataset

*****************************************
** Additional outcome variables (ours)
*****************************************

// Small for gestational age based on 10th percentile 
tab sga_10, missing
recode sga_10 (2=0), gen(sml_gest_10)

label val sml_gest_10 yesno
label var sml_gest_10 "Small for gestation age: 10th percentile"

// Infant mortality
*Note: coded "Unknown" as missing
tab inflive5, miss
recode inflive5 (2=1)(1=0), gen(inf_mortality)

label val inf_mortality yesno
label var inf_mortality "Infant Mortality"

// Very low birthweight (<1500 grams)
tab gram_naphsis, missing
gen very_low_bw = .
replace very_low_bw = 0 if gram_naphsis >= 1625 & !missing(gram_naphsis) // No
replace very_low_bw = 1 if gram_naphsis <= 1375 & gram_naphsis >= 125  & !missing(gram_naphsis)
replace very_low_bw = . if gram_naphsis == .

label val very_low_bw yesno
label var very_low_bw "Very Low Birth Weight"
note very_low_bw: PRAMS categories cut off at 1499; Coded <1500 as very low birth weight

/* Infant in ICU
tab inf_icu, missing
recode inf_icu (1=0) (2=1), gen(infant_icu)

label val infant_icu yesno
label var infant_icu "Infant in INC after birth"
*/

// Depressed since the birth 
* The origianal PRAMS variable is coded well as a five point scale. Creating a binary here
* = Yes if mh_ppdpr = "Always" or "Often/Almost Always" depressed
* = No if mh_ppdpr = "Sometimes" "Rarely" "Never" depressed
tab mh_ppdpr, miss
gen mat_dpr_sb = .
replace mat_dpr_sb = 0 if mh_ppdpr == 3 | mh_ppdpr == 4 | mh_ppdpr == 5 // No
replace mat_dpr_sb = 1 if mh_ppdpr == 1 | mh_ppdpr == 2 // Yes

label val mat_dpr_sb yesno
label var mat_dpr_sb "Depressed since birth"
note mat_dpr_sb: Yes if mh_ppdpr = "Always" or "Often/Almost Always" depressed; = No if mh_ppdpr = "Sometimes" "Rarely" "Never" depressed

// No interest in doing things since birth
* The origianal PRAMS variable is coded well as a five point scale. Creating a binary here
* = Yes if mh_ppint = "Always" or "Often/Almost Always" little interest
* = No if mh_ppint = "Sometimes" "Rarely" "Never" little interest
tab mh_ppint, miss
gen mat_int_sb = .
replace mat_int_sb = 0 if mh_ppint == 3 | mh_ppint == 4 | mh_ppint == 5 // No
replace mat_int_sb = 1 if mh_ppint == 1 | mh_ppint == 2 // Yes

label val mat_int_sb yesno
label var mat_int_sb "Little interest doing things since birth"
note mat_int_sb: Yes if mh_ppint = "Always" or "Often/Almost Always" little interest; = No if mh_ppint = "Sometimes" "Rarely" "Never" little interest

//Postpartum depression
tab pp_depress, missing
recode pp_depress (1=0) (2=1), gen(mat_pp_depress)
label val mat_pp_depress yesno
label var mat_pp_depress "Post-partum depression"

// Drank before pregnancy (binary)
tab drink_3mb, mis
gen drink_3mb_d = .
replace drink_3mb_d = 0 if drink_3mb == 1
replace drink_3mb_d = 1 if drink_3mb == 2 | drink_3mb == 3

label val drink_3mb_d yesno
label var drink_3mb_d "Drank 3 months before pregnancy?"

// Drank before pregnancy (PRAMS categories)
recode drk8_3b_raw (6=1) (5=2) (4=3) (3=4) (2=5) (1=6), gen(drink_prams_pre)

label def drink_prams_cat 1 "0" 2 "<1" 3 "1-3" 4 "4-7" 5 "8-13" 6 "14+"
label val drink_prams_pre drink_prams_cat
label var drink_prams_pre "# drinks/week 3mb"

/* Drank in last trimester (PRAMS categories)

recode drk6_3l (6=1) (.s=1) (5=2) (4=3) (3=4) (2=5) (1=6), gen(drink_prams_preg)

label val drink_prams_preg drink_prams_cat
label var drink_prams_preg "# drinks/week last trimester"

 Drank in last trimester (binary)
tab drk6_3l, miss
gen drink_3tri = .
replace drink_3tri = 0 if drk6_3l == 6 | drk_2yrs == 1 // Didn't drink then
replace drink_3tri = 1 if drk6_3l >=1 & drk6_3l <=5 // Yes

label val drink_3tri yesno
label var drink_3tri "Drank is last trimester"


//Drank 4 or more drinks/week in last trimester
gen binge_drink_3tri = .
replace binge_drink_3tri = 0 if drink_prams_preg < 4 & drink_prams_pre >= 3 
replace binge_drink_3tri = 1 if drink_prams_preg >= 4 & drink_prams_pre >= 3 
replace binge_drink_3tri = . if missing(drink_prams_pre) | missing(drink_prams_preg)

label val binge_drink_3tri yesno
label var binge_drink_3tri "Drank 4+ drinks/week in last trimester if 1+ drink before preg"
*/ 

// Abused by husband or partner (IPV) during pregnancy
tab pad6hus, miss
recode pad6hus (1=0) (2=1), gen(abuse_preg)
label val abuse_preg yesno
label var abuse_preg "Abused by husband/partner during pregnancy"

// IPV before pregnancy
tab pab6hus, miss
recode pab6hus (1=0) (2=1), gen(abuse_pre)
label val abuse_pre yesno
label var abuse_pre "Abused by husband/partner before pregnancy"

// Breastfed for 3 months if it has been 3 months since birth
tab bf5weeks, miss
tab infq_age_mod, miss
gen bf_3mo = .
replace bf_3mo = 0 if infq_age_mod >= 91 & (bf5weeks < 13 | bf5weeks ==84 | bf5weeks == 85) // 91 days+ and less than 13 weeks of bf
replace bf_3mo = 1 if infq_age_mod >= 91 & (bf5weeks >= 13 & bf5weeks != 84 & bf5weeks != 85) // 91 days+ and 13+ weeks of bf

label val bf_3mo yesno
label var bf_3mo "Breastfed for 3 months if baby is 13+ weeks"

// Gestational age (grouped)
tab gest_wk_naphsis, missing
clonevar gest_wk_cat = gest_wk_naphsis
label def gest_wk_cat 1 "$<$= 27" 2 "28-33" 3 "34-36" 4 "37-42" 5 "43+"
label val gest_wk_cat gest_wk_cat

// Talk with doctor about breastfeeding during prenatal care visit
tab ask_bf , mis
recode ask_bf (1=0) (2=1), gen(talk_bf_preg)
label val talk_bf_preg yesno
label var talk_bf_preg "HCW talked about breastfeeding during prenatal visit"

// Postpartum check up
tab ppv_chk, missing
recode ppv_chk (1=0) (2=1), gen(mat_ppv)
label val mat_ppv yesno
label var mat_ppv "Had a postpartum checkup since baby born"

// Maternal weight gain
tab momlbs, miss

// Smoke now?
*Creating categories to match Lindberg et al categories
*NOTE: those that report not smoking in the past two years are categorized as 0 cigarettes
*chanigng to use the _raw variable because there are less missing values
tab smk6_3n, miss //81% missing
tab smk6_3n_raw , mis //76% missing
gen smoke_prams_now_cat = .
replace smoke_prams_now_cat = 1 if smk6_3n == 7 | smk2yrs == 1 // No smoking
replace smoke_prams_now_cat = 2 if smk6_3n == 4 | smk6_3n == 5 | smk6_3n == 6 // 1-10
replace smoke_prams_now_cat = 3 if smk6_3n == 1 | smk6_3n == 2 | smk6_3n == 3 // 11+ 

label val smoke_prams_now_cat smoke_cat_lind
label var smoke_prams_now_cat "Cigarettes per day now, KL categories"
note smoke_prams_now_cat: this variable is used to mimick the categories from Lindberg et al

*Creating a binary variable
gen smoke_prams_now_d = .
replace smoke_prams_now_d = 0 if smoke_prams_now_cat == 1
replace smoke_prams_now_d = 1 if smoke_prams_now_cat == 2 | smoke_prams_now_cat ==3

label val smoke_prams_now_d yesno
label var smoke_prams_now_d "Smoke now?"

//current contraception use. Specifically, the likelihood that they aren't contracepting but do not want to get pregnant.

/*potential breakdown: 
using contraception (Q50 Yes)
not using contraception and want to get preg (Q50 No and Q51b checked)
not using contraception and other (Q50 No and Q51b not checked)
*/

*Part 1: clone and recode variables used to construct value
*bcb_preg has 77% missing--also unsure if PP represents pre-pregnancy pr post-partum wanting to get pregnant?
foreach var in bc_now4 bcb_preg {
	clonevar mat_`var' = `var'
	recode mat_`var' (1=0) (2=1)
	label val mat_`var' yesno
}

*Part 2: create new variable
gen bc_why_pp = .
replace bc_why_pp = 1 if mat_bc_now4 == 1 // Using contraception
replace bc_why_pp = 2 if mat_bc_now4 == 0 & mat_bcb_preg == 1 // Want to get preg
replace bc_why_pp = 3 if mat_bc_now4 == 0 & mat_bcb_preg == 0 // No BC and did not endorse want to get preg

label def bc_why_pp 1 "Using BC" 2 "Want to get pregnant-No BC" 3 "Does not want to get preg-No BC"
label val bc_why_pp bc_why_pp
label var bc_why_pp "Current contraception use"

//Recommended weight gain based on BMI
gen rec_weight_gain = .
*Underweight				BMI <18.5				Recommended Gain 28–40
replace rec_weight_gain = 1 if mom_bmig_bc == 1 & (momlbs >= 28 & momlbs <= 40) 
replace rec_weight_gain = 0 if mom_bmig_bc == 1 & (momlbs < 28 | momlbs > 40) & !missing(momlbs)
*Normal Weight				BMI 18.5–24.9			Recommended Gain 25–35
replace rec_weight_gain = 1 if mom_bmig_bc == 2 & (momlbs >= 25 & momlbs <= 35) 
replace rec_weight_gain = 0 if mom_bmig_bc == 2 & (momlbs < 25 | momlbs > 35) & !missing(momlbs)
*Overweight					BMI 25–29.9				Recommended Gain 15–25
replace rec_weight_gain = 1 if mom_bmig_bc == 3 & (momlbs >= 15 & momlbs <= 25) 
replace rec_weight_gain = 0 if mom_bmig_bc == 3 & (momlbs < 15 | momlbs > 25) & !missing(momlbs)
*Obese						BMI 30+					Recommended Gain 11–20
replace rec_weight_gain = 1 if mom_bmig_bc == 4 & (momlbs >= 11 & momlbs <= 20) 
replace rec_weight_gain = 0 if mom_bmig_bc == 4 & (momlbs < 11 | momlbs > 20) & !missing(momlbs)
*Missing
replace rec_weight_gain = . if mom_bmig_bc == . | momlbs == .

label val rec_weight_gain yesno
label var rec_weight_gain "Recommended weight gain based on BMI?"

********************************************
*************************
** Change variables (likely not using these; will probably use the worsening and improving variables below)
*************************
********************************************

//Change in smoking
tab smk6c_pp, m
label def smoke_change 1 "Nonsmoker" 2 "Smoker who quit" 3 "#Cigs reduced" 4 "#Cigs same/more" 5 "Nonsmoker resumed"
label val smk6c_pp smoke_change

*Scheme: 0 = decrease in # of cigs smoked or stayed nonsmoker, 1 = returning to smoking the same # of cigs as before or increase
gen smoke_change_pp =.
replace smoke_change_pp = 0 if smk6c_pp == 1 | smk6c_pp == 2 | smk6c_pp == 3
replace smoke_change_pp = 1 if smk6c_pp == 4 | smk6c_pp == 5

label def smoke_change_pp 0 "Decrease #cigs or nonsmoker" 1 "Same or more #cigs"
label val smoke_change_pp smoke_change_pp
label var smoke_change_pp "Change in smoking, 3 months before preg to now"

tab smk6c_pp smoke_change_pp, m


//Change in IPV

*Abuse vars refer to husband/partner, but I've included the other abuse vars here too 

tab1 pab6hus pab_xhus pab_oth pab_fam pad6hus pad_xhus pad_oth pad_fam , mis
foreach y in pab6hus pab_xhus pab_oth pab_fam pad6hus pad_xhus pad_oth pad_fam {
	recode `y' (1=0)
	recode `y' (2=1)
	tab `y' , mis
}


tab abuse_preg, m
tab abuse_pre, m
gen abuse_change = .
replace abuse_change = 0 if (abuse_pre == 0 & abuse_preg == 0)
replace abuse_change = 0 if (abuse_pre == 1 & abuse_preg == 0)
replace abuse_change = 0 if (abuse_pre == 1 & abuse_preg == 1)
replace abuse_change = 1 if (abuse_pre == 0 & abuse_preg == 1)

********************************************
*************************
** Maternal Outcome Change variables for worsening or improving
*************************
********************************************

// Smoking

//Recode original smoking categories to be least to greatest--changed both to _raw, has 76% missing values instead of ~81%
recode smk6_3b_raw (7=1) (.s=1) (6=2) (5=3) (4=4) (3=5) (2=6) (1=7), gen(smoke_prams_pre)
label def smoke_prams_cat 1 "0" 2 "$<$1"  3 "1-5" 4 "6-10" 5 "11-20" 6 "21-40" 7 "41+"
label val smoke_prams_pre smoke_prams_cat
label var smoke_prams_pre "Cigarettes per day 3 months before preg"
tab smoke_prams_pre smk6_3b, m

recode smk6_3n_raw (7=1) (.s=1) (6=2) (5=3) (4=4) (3=5) (2=6) (1=7), gen(smoke_prams_now)
label val smoke_prams_now smoke_prams_cat
label var smoke_prams_now "Cigarettes per day now"
tab smoke_prams_now smk6_3n, m

tab smoke_prams_now if smoke_prams_now > smoke_prams_pre & !missing(smk6_3b_raw)

/* Scheme for Improving variable (for those who smoked before)
-improve = 0: If smoking before = smoking now OR smoke before < smoke now
-improve = 1: If smoking before > smoking now */

gen smoke_improve = .
replace smoke_improve = 0 if smoke_prams_pre != 1 & (smoke_prams_pre <= smoke_prams_now) & ///
	(!missing(smoke_prams_pre) | !missing(smoke_prams_now)) 
replace smoke_improve = 1 if smoke_prams_pre > smoke_prams_now & ///
	(!missing(smoke_prams_pre) | !missing(smoke_prams_now)) 
replace smoke_improve = . if smoke_prams_pre == 1 // Did not smoke before (is caputured in the code above, but just in case)

label val smoke_improve yesno
label var smoke_improve "Smoking improved from before preg to now"

/* Scheme for  Worsening variable (for those who smoke now):
-worse = 0: If smoke before = smoke now OR smoke before > smoke now
-worse = 1: If smoking before < smoking now */

gen smoke_worse = .
replace smoke_worse = 0 if smoke_prams_pre != 7 & smoke_prams_pre >= smoke_prams_now ///
	& (!missing(smoke_prams_pre) | !missing(smoke_prams_now)) 
replace smoke_worse = 1 if smoke_prams_pre != 7 & smoke_prams_pre < smoke_prams_now & ///
	(!missing(smoke_prams_pre) | !missing(smoke_prams_now)) 
replace smoke_worse = . if smoke_prams_pre == 7 // those in highest category are not eligible for worsening

label val smoke_worse yesno
label var smoke_worse "Smoking worsened from before preg to now"

*****************************************
// Depression Option One (less inclusive)
*****************************************
* Identify depressed since birth if mom answered often or always to both depressed AND little interest in doing things since birth
*
tab mat_dpr_sb mat_int_sb, m
gen depression_sb = .
replace depression_sb = 0 if mat_dpr_sb == 0 | mat_int_sb == 0
replace depression_sb = 1 if mat_dpr_sb == 1 & mat_int_sb == 1

label val depression_sb yesno
label var depression_sb "Depressed & Little interest since birth"
note depression_sb: Referencing Salimi 2014 Depression and Smoking article to construct the depression since birth variable. If mother reported depressed AND little interest as almost always or always, coded as depressed since birth.

tab depression_sb mat_pp_depress, m

/* Depression improve (for people who are depressed at baseline) 
0: same (still depressed)
1: better (no longer depressed) */
gen depress_improve = .
replace depress_improve = 0 if depression_pre == 1 & depression_sb == 1
replace depress_improve = 1 if depression_pre == 1 & depression_sb == 0

label val depress_improve yesno
label var depress_improve "Depression improved - Salimi PP"
			
/* Depression worse (for people who are not depressed at baseline)
0: still not depressed
1: depressed after */
gen depress_worse = .
replace depress_worse = 0 if depression_pre == 0 & depression_sb == 0
replace depress_worse = 1 if depression_pre == 0 & depression_sb == 1

label val depress_worse yesno
label var depress_worse "Depression worsened - Salimi PP"

*****************************************
// Depression Option Two (more inclusive)
*****************************************
*The below does the same coding chages for depression, but it uses the PRAMS postpartum depression variable mat_pp_depress
*instead of the newly constructed one depression_sb (which is BOTH felt depressed and little interest since birth)
*likely going to use this one but keeping the other coding above for reference
gen depress_improve_prams = .
replace depress_improve_prams = 0 if depression_pre == 1 & mat_pp_depress == 1
replace depress_improve_prams = 1 if depression_pre == 1 & mat_pp_depress == 0

label val depress_improve_prams yesno
label var depress_improve_prams "Depression improved - PRAMS PP"

/* Depression worse (for people who are not depressed at baseline)
0: still not depressed
1: depressed after */
*Test with PRAMS postpartum depression
gen depress_worse_prams = .
replace depress_worse_prams = 0 if depression_pre == 0 & mat_pp_depress == 0
replace depress_worse_prams = 1 if depression_pre == 0 & mat_pp_depress == 1

label val depress_worse_prams yesno
label var depress_worse_prams "Depression worsened - PRAMS PP"
			
// IPV
tab abuse_pre abuse_preg, m

/* Abuse improve (for people who were abused at baseline) 
0: same (still abused)
1: better (no longer abused) */
gen abuse_improve = .
replace abuse_improve = 0 if abuse_pre == 1 & abuse_preg == 1
replace abuse_improve = 1 if abuse_pre == 1 & abuse_preg == 0  

label val abuse_improve yesno
label var abuse_improve "Abuse improved (no longer abused)"
    
/* Abuse worse (for people who are not abused at baseline)
0: still not abused
1: abused after */

gen abuse_worse = .
replace abuse_worse = 0 if abuse_pre == 0 & abuse_preg == 0
replace abuse_worse = 1 if abuse_pre == 0 & abuse_preg == 1 

label val abuse_worse yesno
label var abuse_worse "Abuse worsened (now abused)"

********************************************
*************************
** Pregnancy Outcome Change variables for quit/improving
*************************
********************************************

//dummy variables to measure quitting
tab smoke_3mb_d, m
tab drink_3mb_d, m
tab smoke_3tri, m
*tab drink_3tri, m

//quit smoking in 3rd trimester
gen quit_smoking_3tri = .
replace quit_smoking_3tri = 0 if smoke_3mb_d == 1 & smoke_3tri == 1 //still smoking
replace quit_smoking_3tri = 1 if smoke_3mb_d == 1 & smoke_3tri == 0 //stopped smoking

label val quit_smoking_3tri yesno
label var quit_smoking_3tri "Quit smoking during third trimester"

//quit smoking in 1st or 2nd trimester
gen quit_smoking_1tri_2tri = .
replace quit_smoking_1tri_2tri = 0 if smoke_3mb_d == 1 & cig_1tri > 0 | cig_2tri > 0  //still smoking
replace quit_smoking_1tri_2tri = 1 if smoke_3mb_d == 1 & cig_1tri == 0 & cig_2tri == 0  //stopped smoking
replace quit_smoking_1tri_2tri = . if missing(cig_1tri) | missing(cig_2tri)
replace quit_smoking_1tri_2tri = . if smoke_3mb_d == 0

label val quit_smoking_1tri_2tri yesno
label var quit_smoking_1tri_2tri "Quit smoking during first or second trimester"

/*reduce drinking--no data on drinking during pregnancy
gen reduce_drink_3tri = .
replace reduce_drink_3tri = 0 if drink_prams_preg >= drink_prams_pre & drink_prams_pre >= 3
replace reduce_drink_3tri = 1 if drink_prams_preg < drink_prams_pre & drink_prams_pre >= 3
replace reduce_drink_3tri = . if missing(drink_prams_pre) | missing(drink_prams_preg)

label val reduce_drink_3tri yesno
label var reduce_drink_3tri "Reduced drinking during preg if 1+ drinks/week before preg"
*/

**********************************************
** Generate dummy variables for Table 1 and QC
**********************************************

local factor mat_age_cat birth_num mat_race_hisp mat_ed_cat
foreach var of varlist `factor' {
tab `var', gen(`var'_d)
}

* Label dummy variables
label var mat_age_cat_d1 "Age $<$=19"
label var mat_age_cat_d2 "Age 20-24"
label var mat_age_cat_d3 "Age 25-29"
label var mat_age_cat_d4 "Age 30=$<$"
label var birth_num_d1 "First Birth"
label var birth_num_d2 "Second Birth"
label var birth_num_d3 "Third Birth or Higher"
label var mat_race_hisp_d1 "Non-Hispanic White"
label var mat_race_hisp_d2 "Hispanic"
label var mat_race_hisp_d3 "Non-Hispanic Black"
label var mat_race_hisp_d4 "Non-Hispanic Other"
label var mat_ed_cat_d1 "Less than High School"
label var mat_ed_cat_d2 "High School"
label var mat_ed_cat_d3 "Some College"
label var mat_ed_cat_d4 "College +"

*These variable names are helpful for automating tables
g White = (mat_race_hisp ==1)
g Hispanic = (mat_race_hisp ==2)
g Black = (mat_race_hisp ==3)
g Other = (mat_race_hisp ==4)

/* QC dummy variables with original
// Maternal age
foreach a in 1 2 3 4 {
	tab mat_age_cat mat_age_cat_d`a', miss
}
// Birth order
foreach a in 1 2 3 {
	tab birth_num birth_num_d`a', miss
}

// Maternal race
foreach a in 1 2 3 4 {
	tab mat_race_hisp mat_race_hisp_d`a', miss
}
*/

save "data", replace

