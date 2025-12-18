*Stata needs these "sysdir" commands to find the paths to user-written Stata-commands ("qqvalue").*/
*These commands can be downloaded manually "findit qqvalue" on the Stata command prompt, provided access to the internet*/
*(i.e. not in Bianca). I've  added a folder with a lot of user-written*/
*commands in /proj/sens2024569/lung_function_data/plus*/

*Change to your preferred ado-files folder.*/
sysdir set PLUS "/proj/sens2024569/lung_function_data/plus/"
sysdir set PERSONAL "/proj/sens2024569/lung_function_data/plus/"

clear
clear mata
clear matrix
set maxvar 6500
*basic2 broaden1 broaden2 extended1 extended2
*CHECK hscrp_res!!!!!
foreach outcome in r5_zscore r20_zscore x5_zscore ax_zscore fres_zscore hscrp_res{
	foreach adj in any_cvd_dis any_resp_dis any_meds any_abn_spiro basic1 full1 full2{ 
		import delimited "/proj/sens2024569/microbiota_transfer/scapis_metagenomics_mgs_annotations_v1.0.tsv",clear varnames(1)
		replace mgs_id=subinstr(mgs_id,"hMGS.","hmgs",.)
		keep mgs_id maintax
		rename mgs_id Variable
		save "/proj/sens2024569/lung_function_data/Results/species_names.dta",replace

		use "/proj/sens2024569/lung_function_data/MyData/Dataset_Martin_20251015.dta",clear
		cd "/proj/sens2024569/lung_function_data/Results/"

		*specification of outcome variable*/
		global options ""
		global outcome "`outcome'"
		global adjustment_type "`adj'" 
		*choose from "basic", "full", "extended"*/
		*NEW CODE
		global transform "log10" 
		*choose from "log2" "log10" "none" */
		global string_variables_in_model "extraction_plate" 
		*Stata needs all variables in the regression model to be numeric*/
		global model "regress" 
		*regress, ologit, logit...*/
		global prev=0.10 
		if "${model}"=="ologit" global options ",or"

		*the prevalence threshold for filtering. Should be higher for asthma (due to lower power)*/

		*loop for making string variables into numeric
		foreach var of global string_variables_in_model{
			rename `var' tmp
			encode tmp,gen(`var')
			drop tmp
		}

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

		if "${adjustment_type}"=="any_meds"{
			global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.ppi_metabolites_6m c.antibiotics_6m c.sys_steroids_6m c.fiber c.diabetes_3cat c.asthma_3cat c.bmi"
			keep if any_meds==0
		}
		if "${adjustment_type}"=="any_cvd_dis"{
			global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.ppi_metabolites_6m c.antibiotics_6m c.sys_steroids_6m c.fiber c.diabetes_3cat c.asthma_3cat c.bmi"
			keep if any_cvd_dis==0
		}
		if "${adjustment_type}"=="any_resp_dis"{
			global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.ppi_metabolites_6m c.antibiotics_6m c.sys_steroids_6m c.fiber c.diabetes_3cat c.asthma_3cat c.bmi"
			keep if any_resp_dis==0
		}
		if "${adjustment_type}"=="any_abn_spiro"{
			global adjustment_covariates "c.sex c.age i.extraction_plate i.birth_country i.smokestatus i.education i.physical_activity c.ppi_metabolites_6m c.antibiotics_6m c.sys_steroids_6m c.fiber c.diabetes_3cat c.asthma_3cat c.bmi"
			drop if any_abn_spiro==1		
		}
		preserve
		foreach var of varlist hmgs*{
			replace `var'=. if `var'==0
		}
		egen min1=rowmin(hmgs*)
		egen min2=min(min1)
		sum min2
		********NEW CODE****************
		if "${transform}"=="log2" global add_species=(r(mean)/2)
		if "${transform}"=="log10" global add_species=(r(mean)/10)
		**********************************
		*finns ett argument för att ändra till global add_species=(r(mean)/10) för log10, men jag har inte gjort detta - UH
		restore

		*filtering step. Remove all species below a certain prevalence threshold
		foreach var of varlist hmgs*{ 
			assert `var'!=.
			gen prev=1 if `var'>0
			replace prev=0 if `var'==0
			sum prev
			if `=r(mean)'<${prev} drop `var'
			drop prev
		}

		*Regression step
		cap postclose myfile
		postfile myfile str20 Variable double est pvalue lci hci N prev str400 covariates double est_5_95 lci_5_95 hci_5_95 using Results_${outcome},replace
		*loops over all hg3a* variables
		foreach var of varlist hmgs* shannon inv_simpson richness{
				gen prev=(`var'!=0)
				********NEW CODE**************
			if "${transform}"=="log2" & "`var'"!="shannon" & "`var'"!="inv_simpson" & "`var'"!="richness"{
				assert `var'>=0
				gen tmp=log(`var')/log(2) if `var'!=0	
				replace tmp=log(`var'+${add_species})/log(2) if `var'==0
				replace `var'=tmp
				drop tmp
			}
			if "${transform}"=="log10" & "`var'"!="shannon" & "`var'"!="inv_simpson" & "`var'"!="richness"{
				gen tmp=log10(`var') if `var'!=0	
				replace tmp=log10(`var'+${add_species}) if `var'==0
				replace `var'=tmp
				drop tmp
			}
			**************************************
			${model} ${outcome} `var' ${adjustment_covariates} ${options}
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
				post myfile ("`var'") (A[1,1]) (A[4,1]) (A[5,1]) (A[6,1]) (e(N)) (`prevalence') (e(cmdline)) (`ESize') (`LB') (`UB')
			}
			if _rc!=0{
				post myfile ("`var'") (.) (.) (.) (.) (.) (.) ("") (.) (.) (.)
			}
			drop prev
		}
		postclose myfile

		*Calculation of false discovery rates and creation of tables
		*preserve
		use "Results_${outcome}.dta",clear
		qqvalue pval if !inlist(Variable,"shannon","inv_simpson","richness"),method(simes) qvalue(qvalue)	
		
		gen sig_tmp=(qvalue<0.05)
		replace sig_tmp=. if inlist(Variable,"shannon","inv_simpson","richness")
		egen N_significant_species=sum(sig_tmp)
		gen pos_sig=1 if qvalue<0.05 & est>0
		gen neg_sig=1 if qvalue<0.05 & est<0
		egen N_significant_positive_species=sum(pos_sig)
		egen N_significant_negative_species=sum(neg_sig)
		gen estimate=string(est,"%9.2f")+" ("+string(lci,"%9.2f")+", "+string(hci,"%9.2f")+")"
		gen estimate_5_95=string(est_5_95,"%9.3f")+" ("+string(lci_5_95,"%9.3f")+", "+string(hci_5_95,"%9.3f")+")"

		local minimum_positive_estimate=.
		local maximum_positive_estimate=.
 		local minimum_negative_estimate=.
		local maximum_negative_estimate=.

 		local minimum_positive_estimate_5_95=.
		local maximum_positive_estimate_5_95=.
 		local minimum_negative_estimate_5_95=.
		local maximum_negative_estimate_5_95=.	
		
		preserve
		keep if qvalue<0.05 & est>0
		count
		if `=r(N)'!=0{		
			sort est
			local minimum_positive_estimate "`=estimate[1]'"
			local maximum_positive_estimate "`=estimate[_N]'"
			sort est_5_95
			local minimum_positive_estimate_5_95 "`=estimate_5_95[1]'"
			local maximum_positive_estimate_5_95 "`=estimate_5_95[_N]'"
		}
		restore

		preserve
		keep if qvalue<0.05 & est<0
		count
		if `=r(N)'!=0{
			sort est
			local minimum_negative_estimate "`=estimate[1]'"
			local maximum_negative_estimate "`=estimate[_N]'"
			sort est_5_95
			local minimum_negative_estimate_5_95 "`=estimate_5_95[1]'"
			local maximum_negative_estimate_5_95 "`=estimate_5_95[_N]'"
		}
		restore		
		
 		gen minimum_positive_estimate="`minimum_positive_estimate'"
		gen maximum_positive_estimate="`maximum_positive_estimate'"
 		gen minimum_negative_estimate="`minimum_negative_estimate'"
		gen maximum_negative_estimate="`maximum_negative_estimate'"

 		gen minimum_positive_estimate_5_95="`minimum_positive_estimate_5_95'"
		gen maximum_positive_estimate_5_95="`maximum_positive_estimate_5_95'"
 		gen minimum_negative_estimate_5_95="`minimum_negative_estimate_5_95'"
		gen maximum_negative_estimate_5_95="`maximum_negative_estimate_5_95'"			
		
		merge 1:1 Variable using "/proj/sens2024569/lung_function_data/Results/species_names.dta",nogenerate keep(master match)
		keep maintax Variable estimate pval qval est prev lci hci N covariates estimate_5_95 est N_significant_species N_significant_positive_species N_significant_negative_species maximum* minimum*
		order maintax prev Variable estimate pval qval est lci hci N covariates estimate_5_95 est N_significant_species N_significant_positive_species N_significant_negative_species maximum* minimum*
		replace prev=. if inlist(Variable,"shannon","inv_simpson","richness")
		format pval qval %9.3f
		export excel "/proj/sens2024569/lung_function_data/Results/Results_${transform}.xlsx",sheet("${outcome}_${adjustment_type}",replace) firstrow(variables)
		cd "/proj/nobackup/sens2024569/wharf/ulfha881/ulfha881-sens2024569/"
		cap export excel "Results_${transform}.xlsx",sheet("${outcome}_${adjustment_type}",replace) firstrow(variables)
	}
}
