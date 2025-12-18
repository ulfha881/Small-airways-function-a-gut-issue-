*Change to your preferred ado-files folder.*/
sysdir set PLUS "/proj/sens2024569/lung_function_data/plus/"
sysdir set PERSONAL "/proj/sens2024569/lung_function_data/plus/"

clear
clear mata
clear matrix
set maxvar 6500

cd "/proj/sens2024569/lung_function_data/Results/"
*specification of outcome variable*/
global options ""
global adjustment_type "full2" 
*choose from "basic", "full", "extended"*/
*NEW CODE
global transform "log10" 
*choose from "log2" "log10" "none" */
global string_variables_in_model "extraction_plate" 
*Stata needs all variables in the regression model to be numeric*/
global model "regress" 
*regress, ologit, logit...*/
global prev=0.10 
*put the name here of the variable that is to be used in the sensitivity analysis. Has to be a numeric 0/1 variable.
*The "1s" will be dropped in the analysis. If running the main analysis, set this to blank ("").
global sensitivity "asthma_curr" 
if "${model}"=="ologit" global options ",or"

*the prevalence threshold for filtering. Should be higher for asthma (due to lower power)*/

*covariate adjustments. Continuous covariates can (but doesn't have to) have the prefix "c.", whereas
*categorical covariates need the prefix "i.". Binary covariates (two categories) can be either "c." or "i.".
if "${adjustment_type}"=="basic1" global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country"
if "${adjustment_type}"=="basic2" global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country c.bmi"
if "${adjustment_type}"=="broaden1" global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.fiber" 
if "${adjustment_type}"=="broaden2" global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.fiber c.bmi" 
if "${adjustment_type}"=="extended1" global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.ppi_metabolites_6m c.antibiotics_6m c.sys_steroids_6m c.fiber" 
if "${adjustment_type}"=="extended2" global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.ppi_metabolites_6m c.antibiotics_6m c.sys_steroids_6m c.fiber c.bmi" 
if "${adjustment_type}"=="full1" global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.ppi_metabolites_6m c.antibiotics_6m c.sys_steroids_6m c.fiber c.diabetes_3cat c.asthma_3cat" 
if "${adjustment_type}"=="full2" global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.ppi_metabolites_6m c.antibiotics_6m c.sys_steroids_6m c.fiber c.diabetes_3cat c.asthma_3cat c.bmi"  

************************"CONSTRUCTING GMM" PART****************************************************************************
use "/proj/sens2024569/lung_function_data/OriginalData/gmm_data.dta",clear

count
local N=`=r(N)'
forv i=1/`N'{
	global gmm`i'=description[`=`i'']
	foreach var of varlist mgs_id*{
		replace `var'=lower(`var')
		replace `var'=subinstr(`var',".","",.)
		global loc`i'="${loc`i'}"+" "+`var'[`=`i'']
	}
}

use "/proj/sens2024569/lung_function_data/MyData/Dataset_Martin_20251015.dta",clear
global loc1 : subinstr global loc1 "  " " ", all

forv i=1/`N'{
	gen gmm`i'=0
	foreach var of global loc`i'{
		cap replace gmm`i'=gmm`i'+`var'
	}
}

drop hmgs*
save "GMM_abundances.dta",replace
**************************************************************************************************************************

*loop for making string variables into numeric
foreach var of global string_variables_in_model{
	rename `var' tmp
	encode tmp,gen(`var')
	drop tmp
}

*we add half the smallest number in the dataset to the log before transforming (log(0) being undefined)*
preserve
foreach var of varlist gmm*{
	replace `var'=. if `var'==0
}
egen min1=rowmin(gmm*)
egen min2=min(min1)
sum min2
********NEW CODE****************
if "${transform}"=="log2" global add_gmm=(r(mean)/2)
if "${transform}"=="log10" global add_gmm=(r(mean)/10)
**********************************
*finns ett argument för att ändra till global add_gmm=(r(mean)/10) för log10, men jag har inte gjort detta - UH
restore

foreach outcome in r5_zscore r20_zscore x5_zscore ax_zscore fres_zscore{
	*Regression step
	cap postclose myfile
	postfile myfile str50 Variable double est pvalue lci hci N prev str400 covariates double est_5_95 lci_5_95 hci_5_95 using GMM_`outcome',replace
	*loops over all gmm variables
	local i=0
	preserve
	foreach var of varlist gmm*{
			local i=`i'+1
			gen prev=(`var'!=0)
			********NEW CODE**************
		if "${transform}"=="log2"{
			assert `var'>=0
			gen tmp=log(`var')/log(2) if `var'!=0	
			replace tmp=log(`var'+${add_gmm})/log(2) if `var'==0
			replace `var'=tmp
			drop tmp
		}
		if "${transform}"=="log10"{
			gen tmp=log10(`var') if `var'!=0	
			replace tmp=log10(`var'+${add_gmm}) if `var'==0
			replace `var'=tmp
			drop tmp
		}
		**************************************
		cap ${model} `outcome' `var' ${adjustment_covariates} ${options}
		if _rc==0{
			matrix A=r(table)
			sum prev if e(sample)==1
			local prevalence=`=r(mean)'
			sum `var' if e(sample)==1,det
			if ("$model"=="ologit" | "$model"=="logit" | "$model"=="poisson") lincom (`=r(p95)'-`=r(p5)')*`var',eform
			if "$model"=="regress" lincom (`=r(p95)'-`=r(p5)')*`var'
			local ESize=`=r(estimate)'
			local LB=`=r(lb)'
			local UB=`=r(ub)'
			post myfile ("${gmm`i'}") (A[1,1]) (A[4,1]) (A[5,1]) (A[6,1]) (e(N)) (`prevalence') (e(cmdline)) (`ESize') (`LB') (`UB')
		}
		if _rc!=0{
			post myfile ("${gmm`i'}") (.) (.) (.) (.) (.) (.) ("") (.) (.) (.)
		}
		drop prev
	}
	postclose myfile
	restore
	preserve
	use "GMM_`outcome'.dta",clear
	qqvalue pvalue,qvalue(qvalue)
	gen sig_tmp=(qvalue<0.05)
	*replace sig_tmp=. if inlist(Variable,"shannon","inv_simpson","richness")
	egen N_significant_species=sum(sig_tmp)
	gen pos_sig=1 if qvalue<0.05 & est>0
	gen neg_sig=1 if qvalue<0.05 & est<0
	egen N_significant_positive_species=sum(pos_sig)
	egen N_significant_negative_species=sum(neg_sig)
	gen estimate=string(est,"%9.2f")+" ("+string(lci,"%9.2f")+", "+string(hci,"%9.2f")+")"
	gen estimate_5_95=string(est_5_95,"%9.3f")+" ("+string(lci_5_95,"%9.3f")+", "+string(hci_5_95,"%9.3f")+")"
	keep Variable estimate pval qval est prev lci hci N covariates estimate_5_95 est N_significant_species N_significant_positive_species N_significant_negative_species
	order prev Variable estimate pval qval est lci hci N covariates estimate_5_95 est N_significant_species N_significant_positive_species N_significant_negative_species
		
	drop prev
	export excel "/home/ulfha881/Desktop/proj/lung_function_data/Results/GMM.xlsx", firstrow(variables) sheet("`outcome'",replace)
	export excel "/proj/nobackup/sens2024569/wharf/ulfha881/ulfha881-sens2024569/GMM.xlsx", firstrow(variables) sheet("`outcome'",replace)
	restore
}


clear
save "GMM_data.dta",replace emptyok

import excel "GMM.xlsx",describe
forv i=1/`=r(N_worksheet)'{
	import excel "GMM.xlsx",describe
	import excel "GMM.xlsx",firstrow clear sheet("`=r(worksheet_`i')'")
	gen Type="`=r(worksheet_`i')'"
	drop estimate
	append using "GMM_data.dta"
	save "GMM_data.dta",replace
}

*NUMBER OF SIGNIFICANT SPECIES (GMM)
cap postclose myfile
postfile myfile double N str20 Model_type str20 Significance_type str20 Outcome_type using "GMM_sig.dta",replace
foreach var3 in IOS{
	foreach var2 in all positive negative{
			preserve
			noi di "`var3' `var2'"
			replace est=-est if strpos(Type,"x5")
			if "`var3'"=="IOS" keep if strpos(Type,"fres") | strpos(Type,"x5") | strpos(Type,"r5") | strpos(Type,"r20") | strpos(Type,"ax")
			if "`var3'"=="CRP" keep if strpos(Type,"hscrp")
			if "`var2'"=="all" keep if qvalue<0.05
			if "`var2'"=="positive" keep if qvalue<0.05 & est>0
			if "`var2'"=="negative" keep if qvalue<0.05 & est<0
			keep Variable
			duplicates drop
			count
			post myfile (`=r(N)') ("`var1'") ("`var2'") ("`var3'")
			restore
	}
}
postclose myfile

preserve
use "GMM_sig.dta"
export excel "/proj/nobackup/sens2024569/wharf/ulfha881/ulfha881-sens2024569/number_of_significant_results_gmm.xlsx",firstrow(variables) replace
restore
